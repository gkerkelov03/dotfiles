# Shared rclone code. Source it, never run it.
# A provider script sets REMOTE, defines provider_create_remote, calls rclone_main.

source "$HOME/dotfiles/home/dot_local/lib/read-keepassxc-entry.sh"

LOCAL_PATH="$HOME/sync"

FLAGS=(
    --filters-file "$HOME/dotfiles/home/dot_config/rclone/ignored-files.txt" # skip files matching these rules
    --create-empty-src-dirs                                                  # sync empty folders too
    --conflict-resolve none                                                  # if both sides changed, don't pick a winner
    --conflict-loser num                                                     # keep both, renamed .conflict1/.conflict2
    --check-access                                                           # refuse to sync without RCLONE_TEST on both sides
    --resilient                                                              # retry normally after minor errors
    --recover                                                                # recover after an interrupted run
)

die() {
    gum-helper show-error "$*"
    exit 1
}

# Gives rclone the config password through the environment, and stops it from
# ever asking. If sync-all already did this, we reuse it.
unlock_config() {
    [[ -n ${RCLONE_CONFIG_PASS:-} ]] && return 0
    local user pass
    read_keepassxc_entry "accessed-in-scripts/rclone-config-password" user pass ||
        die "Couldn't read the rclone config password from KeePassXC"
    export RCLONE_CONFIG_PASS=$pass RCLONE_ASK_PASSWORD=false
}

remote_exists() { rclone listremotes | grep -qx "$REMOTE:"; }
bisync() { rclone bisync "$REMOTE:sync" "$LOCAL_PATH" "${FLAGS[@]}" "$@"; }

do_sync() {
    gum-helper show-step "1/2 Unlocking KeePassXC"
    unlock_config

    gum-helper show-step "2/2 Syncing with $REMOTE"
    remote_exists || die "$REMOTE is not set up. Run with --setup"
    gum-helper spin "Syncing $REMOTE" rclone bisync "$REMOTE:sync" "$LOCAL_PATH" "${FLAGS[@]}" ||
        die "Sync failed. Try --setup to repair it"
}

do_setup() {
    gum-helper show-step "1/5 Unlocking KeePassXC"
    unlock_config

    # encrypt before any remote exists, so secrets never hit the disk in plain text
    gum-helper show-step "2/5 Encrypting the rclone config"
    if ! rclone config encryption check &>/dev/null; then
        rclone config encryption set --password-command "printenv RCLONE_CONFIG_PASS"
    fi

    gum-helper show-step "3/5 Creating the remote"
    if ! remote_exists; then
        provider_create_remote
    fi

    gum-helper show-step "4/5 Preparing the check-access markers"
    mkdir -p "$LOCAL_PATH"
    touch "$LOCAL_PATH/RCLONE_TEST"
    rclone copyto --ignore-existing "$LOCAL_PATH/RCLONE_TEST" "$REMOTE:sync/RCLONE_TEST"

    gum-helper show-step "5/5 First sync"
    if ! bisync; then
        gum-helper confirm "Rebuild with --resync? (the newer copy of each file wins)" ||
            die "Nothing was rebuilt"
        gum-helper spin "Rebuilding sync state for $REMOTE" rclone bisync "$REMOTE:sync" "$LOCAL_PATH" "${FLAGS[@]}" --resync --resync-mode newer ||
            die "Resync failed"
    fi
}

rclone_main() {
    : "${REMOTE:?Set REMOTE before calling rclone_main}"
    gum-helper require-binaries gum-helper rclone

    local mode=${1:-}
    if [[ -z $mode ]]; then
        local choice
        choice=$(gum-helper choose "$REMOTE: what do you want to do?" sync setup) || exit 1
        mode=--$choice
    fi

    case "$mode" in
    --sync) do_sync ;;
    --setup) do_setup ;;
    *)
        gum-helper show-error "Usage: $(basename "$0") [--sync | --setup]"
        exit 2
        ;;
    esac
}
