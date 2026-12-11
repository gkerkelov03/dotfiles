#!/usr/bin/env bash
set -euo pipefail
# Two-way sync of ~/sync with the "sync" folder on Google Drive.
#   google-drive-sync            pick from a menu
#   google-drive-sync --sync     sync now
#   google-drive-sync --setup    first-time setup or repair
#
# KeePassXC entry accessed-in-scripts/rclone-google-drive:
#   UserName = Google OAuth client ID, Password = client secret

source "$HOME/dotfiles/home/dot_local/lib/rclone-common.sh"

REMOTE="google-drive"
FLAGS+=(--drive-skip-gdocs) # skip Google Docs/Sheets/Slides

provider_create_remote() {
    local client_id client_secret
    read_keepassxc_entry "accessed-in-scripts/rclone-google-drive" client_id client_secret ||
        die "Couldn't read the Google client from KeePassXC"

    gum-helper show-info "Your browser will open to sign in to Google"
    rclone config create "$REMOTE" drive scope=drive \
        client_id="$client_id" client_secret="$client_secret" \
        --auto-confirm >/dev/null
}

rclone_main "$@"
