#!/usr/bin/env bash
set -euo pipefail

disabled_components=(
    fish
    foot
    fastfetch
    btop
    micro
    thunar
    starship
    gtk
    qt
    auth
    network
    bluetooth
    pipewire
    clipboard
    fonts
    tools
)

# comma-separated list for --disable-components
disabled_csv=$(
    IFS=,
    echo "${disabled_components[*]}"
)

# install caelestia but enable only the firefox and hypr components
caelestia install --noconfirm --aur-helper paru --disable-components "$disabled_csv"

# set default wallpaper and scheme
caelestia wallpaper -f "$HOME/dotfiles/qwesty/media/hinata.jpg"
caelestia scheme set -n onedark
