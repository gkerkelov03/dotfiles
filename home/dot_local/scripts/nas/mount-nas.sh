#!/usr/bin/env bash
set -euo pipefail

source "$HOME/dotfiles/home/dot_local/lib/read-keepassxc-entry.sh"

nas_foulder_to_mount="//nas.gkerkelov03.com/personal_folder"
mount_point="$HOME/nas"
keepassxc_entry_name="accessed-in-scripts/nas-personal-account"

#the credentials file that we will fill in with credentials from read_keepassxc_entry
#it lives only in ram never touches the disk
creds_file="$XDG_RUNTIME_DIR/nas-creds"

#check if the nas is already mounted. If it is, exit the script
if findmnt -rn --mountpoint "$mount_point" >/dev/null 2>&1; then
    echo "$mount_point is already mounted"
    exit 0
fi

#trap makes it so the code is ran when the script finishes. Its like the finally block of the script
#its mission is to cleanup the temporary file
trap 'rm -f "$creds_file"' EXIT

read_keepassxc_entry "$keepassxc_entry_name" nas_username nas_password || {
    echo "Couldn't read entry '$keepassxc_entry_name'" >&2
    exit 1
}

#umask makes it so the credentials file is created with mode 600
#only you can read or write it. And those permissions are set before the file is
#created so no other user can ever touch it
umask 077

#write username=<username> \n password=<password>\n in the credentials file
printf 'username=%s\npassword=%s\n' "$nas_username" "$nas_password" >"$creds_file"

sudo mount -t cifs "$nas_foulder_to_mount" "$mount_point" \
    -o "credentials=$creds_file,uid=$(id -u),gid=$(id -g),iocharset=utf8,vers=3.1.1"

echo "Successfully mounted $nas_foulder_to_mount at $mount_point"
