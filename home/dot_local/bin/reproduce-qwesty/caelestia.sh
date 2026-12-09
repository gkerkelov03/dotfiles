#!/usr/bin/env bash
set -euo pipefail

source "$HOME/dotfiles/home/dot_local/bin/executable_gum-helper"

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

init_steps 3

# type the password once; the spinner would hide a prompt later
sudo -v

# install caelestia but enable only the firefox and hypr components
spin "Installing caelestia" caelestia install --noconfirm --aur-helper paru --disable-components "$disabled_csv"

show_finished_step "make sure caelestia is installed"

# set default wallpaper and scheme
spin "Setting the wallpaper" caelestia wallpaper -f "$HOME/dotfiles/arch/hinata.jpg"
show_finished_step "set the default wallpaper"

spin "Setting the color scheme" caelestia scheme set -n onedark
show_finished_step "set the onedark scheme"

show_info "Caelestia setup finished!"
