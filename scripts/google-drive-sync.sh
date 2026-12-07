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
# The KeePassXC entry must have these attributes:
#   CLIENT_ID, CLIENT_SECRET   Google OAuth client
#   CONFIG_PASS                password that encrypts rclone.conf

VAULT_ENTRY="accessed-in-scripts/rclone-google-drive"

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

for cmd in gum rclone; do
    command -v "$cmd" >/dev/null || {
        echo "$cmd is required but not installed" >&2
        exit 1
    }
done

step() { gum style --bold --foreground 212 "==> $*"; }
info() { gum log --level info "$*"; }
warn() { gum log --level warn "$*"; }
die() {
    gum log --level error "$*"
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

# Small checks. They only use scalar variables so gum spin can run them
# in a child shell (see spin below).
remote_exists() { rclone listremotes | grep -qx "$REMOTE:"; }
drive_reachable() { rclone lsf "$REMOTE:" --max-depth 1 >/dev/null 2>&1; }
remote_marker_exists() { [[ -n "$(rclone lsf "$REMOTE_PATH" --files-only --include /RCLONE_TEST)" ]]; }
config_encrypted() { rclone config encryption check >/dev/null 2>&1; }

# a setting the remote uses now, e.g. client_id (empty if none)
remote_setting() {
    rclone config show "$REMOTE" 2>/dev/null |
        awk -F' = ' -v key="$1" '$1==key{print $2}' || true
}

# spin "title" function [args...]  runs a function behind a gum spinner

export -f remote_exists drive_reachable remote_marker_exists config_encrypted
export REMOTE REMOTE_PATH LOCAL_PATH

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
        echo "Pick only one of --sync and --setup" >&2
        exit 2
    fi
    MODE=$new
done

# no flag: let the user choose
if [[ -z "$MODE" ]]; then
    choice=$(gum choose --header "Google Drive sync: what do you want to do?" \
        "sync  - two-way sync ~/sync with Google Drive" \
        "setup - first-time setup or repair") || exit 1
    MODE=${choice%% *}
fi

# ------------------------------------------------------------------ modes ---

# loads read_keepassxc_entry, VAULT_PATH and YUBIKEY_SLOT
source "$HOME/dotfiles/scripts/read-keepassxc-entry.sh"

# rclone reads the config password from RCLONE_CONFIG_PASS and must never
# stop to ask for it, because a hidden prompt would just look like a hang
use_config_password() {
    export RCLONE_CONFIG_PASS="$CONFIG_PASS"
    export RCLONE_ASK_PASSWORD=false
}

do_sync() {
    step "Reading the rclone config password from KeePassXC"
    read_keepassxc_entry "$VAULT_ENTRY" CONFIG_PASS || die "Couldn't read '$VAULT_ENTRY' from KeePassXC"
    use_config_password

    step "Syncing ~/sync with Google Drive"
    if bisync; then
        info "Sync finished"
    else
        die "Sync failed. Try --setup to repair it"
    fi
}

do_setup() {
    step "Reading credentials from KeePassXC"
    read_keepassxc_entry "$VAULT_ENTRY" CONFIG_PASS CLIENT_ID CLIENT_SECRET ||
        die "Couldn't read '$VAULT_ENTRY' from KeePassXC"
    use_config_password

    # encrypt first, so the OAuth token is never written to disk in plain text
    step "Checking rclone config encryption"
    if ! config_encrypted; then
        warn "rclone config is not encrypted yet, encrypting it"
        export CONFIG_PASS # for printenv below, keeps the secret out of the process list
        rclone config encryption set --password-command "printenv CONFIG_PASS" ||
            die "Couldn't encrypt the rclone config"
        info "rclone config is now encrypted"
    fi

    step "Checking the rclone remote"
    if ! spin "Looking for remote '$REMOTE'" remote_exists; then
        # new machine: create the remote and sign in to your Google Account
        info "Creating remote '$REMOTE', your browser will open to sign in"
        rclone config create "$REMOTE" drive scope=drive \
            client_id="$CLIENT_ID" client_secret="$CLIENT_SECRET" \
            --auto-confirm >/dev/null
    elif [[ "$(remote_setting client_id)" != "$CLIENT_ID" ||
    "$(remote_setting client_secret)" != "$CLIENT_SECRET" ]]; then
        # client ID or secret changed in KeePassXC: update the remote (signs in once)
        warn "Client ID or secret changed, updating the remote"
        rclone config update "$REMOTE" \
            client_id="$CLIENT_ID" client_secret="$CLIENT_SECRET" \
            --auto-confirm >/dev/null
    fi

    step "Checking access to Google Drive"
    if ! spin "Contacting Google Drive" drive_reachable; then
        # token expired or revoked: sign in again
        warn "Access failed, signing in to Google again"
        rclone config reconnect "$REMOTE:" --auto-confirm >/dev/null
        spin "Contacting Google Drive" drive_reachable ||
            die "Still can't reach Google Drive. Check your connection."
    fi

    step "Preparing folders and check-access markers"
    mkdir -p "$LOCAL_PATH"
    [[ -f "$LOCAL_PATH/RCLONE_TEST" ]] || touch "$LOCAL_PATH/RCLONE_TEST"
    if ! spin "Looking for the remote marker" remote_marker_exists; then
        rclone copyto "$LOCAL_PATH/RCLONE_TEST" "$REMOTE_PATH/RCLONE_TEST"
    fi

    step "Syncing"
    if ! bisync; then
        # first run, changed ignored files or broken state: rebuild from scratch
        warn "Normal sync failed"
        if gum confirm "Rebuild with --resync? (the newer copy of each file wins)"; then
            bisync --resync --resync-mode newer || die "Resync failed"
        else
            die "Setup stopped, nothing was rebuilt"
        fi
    fi

    info "Done. Run this script with --sync whenever you want to sync."
}

case "$MODE" in
sync) do_sync ;;
setup) do_setup ;;
esac
