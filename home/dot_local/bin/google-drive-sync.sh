#!/usr/bin/env bash
set -euo pipefail
# Two-way sync of ~/sync with the "sync" folder on Google Drive.
# Nothing runs in the background: it only syncs when you call it.
#
# Usage:
#   ./google-drive-sync.sh           show a menu to pick --sync or --setup
#   ./google-drive-sync.sh --sync    run a two-way sync now
#   ./google-drive-sync.sh --setup   first-time setup on a new machine, or repair
#                                    (broken sync, changed ignored-files.txt,
#                                    changed credentials in KeePassXC)
#
# Needs in PATH: gum-helper, rclone, gum,
#
# KeePassXC entries (read with read_keepassxc_entry: UserName + Password only):
#   CONFIG_PASS_ENTRY   Password = the password that encrypts rclone.conf
#                       (shared by all rclone configs)
#   CLIENT_ENTRY        UserName = Google OAuth client ID
#                       Password = Google OAuth client secret

CONFIG_PASS_ENTRY="accessed-in-scripts/rclone-config-password"
CLIENT_ENTRY="accessed-in-scripts/rclone-google-drive"

REMOTE="google-drive"
REMOTE_PATH="$REMOTE:sync"
LOCAL_PATH="$HOME/sync"
IGNORED_FILES="$HOME/.config/rclone/ignored-files.txt"

FLAGS=(
    --filters-file "$IGNORED_FILES" # skip files matching these rules
    --drive-skip-gdocs              # skip Google Docs/Sheets/Slides
    --create-empty-src-dirs         # sync empty folders too
    --conflict-resolve none         # if both sides changed, don't pick a winner
    --conflict-loser num            # keep both, renamed .conflict1/.conflict2
    --check-access                  # refuse to sync without RCLONE_TEST on both sides
    --resilient                     # retry normally after minor errors
    --recover                       # recover automatically after an interrupted run
    --max-lock 2m                   # ignore lock files older than 2 minutes
)

# ---------------------------------------------------------------- helpers ---

# gum-helper has to exist before we can use it for anything else
command -v gum-helper >/dev/null || {
    echo "Error: 'gum-helper' is not reachable in PATH." >&2
    exit 1
}
gum-helper require-binaries gum rclone keepassxc-cli fuzzel

# loads read_keepassxc_entry, VAULT_PATH and YUBIKEY_SLOT
source "$HOME/dotfiles/scripts/read-keepassxc-entry.sh"

die() {
    gum-helper show-error "$*"
    exit 1
}

usage() {
    cat >&2 <<EOF
Usage: $(basename "$0") [--sync | --setup]

  --sync    two-way sync ~/sync with Google Drive
  --setup   first-time setup or repair
  (no flag) pick one from a menu
EOF
}

bisync() { rclone bisync "$REMOTE_PATH" "$LOCAL_PATH" "${FLAGS[@]}" "$@"; }

remote_exists() { rclone listremotes | grep -qx "$REMOTE:"; }
config_encrypted() { rclone config encryption check >/dev/null 2>&1; }

# a setting the remote uses now, e.g. client_id (empty if none)
remote_setting() {
    rclone config show "$REMOTE" 2>/dev/null |
        awk -F' = ' -v key="$1" '$1==key{print $2}' || true
}

# Unlocks the vault and hands the rclone config password to rclone.
# rclone must never stop to ask for it, because a hidden prompt would just
# look like a hang.
load_config_password() {
    local unused_user
    read_keepassxc_entry "$CONFIG_PASS_ENTRY" unused_user CONFIG_PASS ||
        die "Couldn't read '$CONFIG_PASS_ENTRY' from KeePassXC"
    export RCLONE_CONFIG_PASS="$CONFIG_PASS"
    export RCLONE_ASK_PASSWORD=false
    unset CONFIG_PASS
}

# ------------------------------------------------------------ arguments ---

MODE=""
for arg in "$@"; do
    case "$arg" in
    --sync) new=sync ;;
    --setup) new=setup ;;
    -h | --help)
        usage
        exit 0
        ;;
    *)
        usage
        exit 2
        ;;
    esac
    if [[ -n "$MODE" && "$MODE" != "$new" ]]; then
        die "Pick only one of --sync and --setup"
    fi
    MODE=$new
done

# no flag: let the user choose
if [[ -z "$MODE" ]]; then
    choice=$(gum-helper choose "Google Drive sync: what do you want to do?" \
        "sync  - two-way sync ~/sync with Google Drive" \
        "setup - first-time setup or repair") || exit 1
    MODE=${choice%% *}
fi

# ------------------------------------------------------------------ modes ---

do_sync() {
    gum-helper show-step "Unlocking KeePassXC"
    load_config_password

    gum-helper show-step "Syncing ~/sync with Google Drive"
    if bisync; then
        gum-helper show-info "Sync finished"
    else
        die "Sync failed. Try --setup to repair it"
    fi
}

do_setup() {
    gum-helper show-step "Reading credentials from KeePassXC"
    load_config_password
    local client_id client_secret
    read_keepassxc_entry "$CLIENT_ENTRY" client_id client_secret ||
        die "Couldn't read '$CLIENT_ENTRY' from KeePassXC"

    # encrypt first, so the OAuth token is never written to disk in plain text
    gum-helper show-step "Checking rclone config encryption"
    if ! config_encrypted; then
        gum-helper show-warning "rclone config is not encrypted yet, encrypting it"
        # printenv keeps the secret out of the process list
        rclone config encryption set --password-command "printenv RCLONE_CONFIG_PASS" ||
            die "Couldn't encrypt the rclone config"
        gum-helper show-info "rclone config is now encrypted"
    fi

    gum-helper show-step "Checking the rclone remote"
    if ! remote_exists; then
        # new machine: create the remote and sign in to your Google Account
        gum-helper show-info "Creating remote '$REMOTE', your browser will open to sign in"
        rclone config create "$REMOTE" drive scope=drive \
            client_id="$client_id" client_secret="$client_secret" \
            --auto-confirm >/dev/null
    elif [[ "$(remote_setting client_id)" != "$client_id" ||
    "$(remote_setting client_secret)" != "$client_secret" ]]; then
        # client ID or secret changed in KeePassXC: update the remote (signs in once)
        gum-helper show-warning "Client ID or secret changed, updating the remote"
        rclone config update "$REMOTE" \
            client_id="$client_id" client_secret="$client_secret" \
            --auto-confirm >/dev/null
    fi

    gum-helper show-step "Checking access to Google Drive"
    if ! gum-helper spin "Contacting Google Drive" \
        rclone lsf "$REMOTE:" --max-depth 1; then
        # token expired or revoked: sign in again
        gum-helper show-warning "Access failed, signing in to Google again"
        rclone config reconnect "$REMOTE:" --auto-confirm >/dev/null
        gum-helper spin "Contacting Google Drive" \
            rclone lsf "$REMOTE:" --max-depth 1 ||
            die "Still can't reach Google Drive. Check your connection."
    fi

    gum-helper show-step "Preparing folders and check-access markers"
    mkdir -p "$LOCAL_PATH"
    [[ -f "$LOCAL_PATH/RCLONE_TEST" ]] || touch "$LOCAL_PATH/RCLONE_TEST"
    # --ignore-existing: only uploads the marker if it isn't on Drive yet
    gum-helper spin "Placing the remote marker" \
        rclone copyto --ignore-existing \
        "$LOCAL_PATH/RCLONE_TEST" "$REMOTE_PATH/RCLONE_TEST" ||
        die "Couldn't place the remote RCLONE_TEST marker"

    gum-helper show-step "Syncing"
    if ! bisync; then
        # first run, changed ignored files or broken state: rebuild from scratch
        gum-helper show-warning "Normal sync failed"
        if gum-helper confirm "Rebuild with --resync? (the newer copy of each file wins)"; then
            bisync --resync --resync-mode newer || die "Resync failed"
        else
            die "Setup stopped, nothing was rebuilt"
        fi
    fi

    gum-helper show-info "Done. Run this script with --sync whenever you want to sync."
}

case "$MODE" in
sync) do_sync ;;
setup) do_setup ;;
esac
