#!/usr/bin/env bash
set -euo pipefail

source "$HOME/dotfiles/home/dot_local/bin/executable_gum-helper"

if [[ $EUID -eq 0 ]]; then
    show_error "Do not run this script as root."
    exit 1
fi

packages_file="$HOME/dotfiles/qwesty/packages.json"
mapfile -t all_packages < <(jq -r '.[] | keys_unsorted[] | select(length > 0)' "$packages_file")
failed_pkgs=()
current_step=0
total_steps=$((2 + ${#all_packages[@]})) # update system + paru + one per package

show_finished_step() {
    current_step=$((current_step + 1))
    show_step "Step $current_step/$total_steps: $1"
}

install_paru() {
    local tmp rc=0
    tmp=$(mktemp -d) || return 1

    git clone --depth=1 https://aur.archlinux.org/paru-bin.git "$tmp/paru" &&
        (cd "$tmp/paru" && makepkg -si --noconfirm) || rc=$?

    rm -rf "$tmp"
    return "$rc"
}

# type the password once; the spinner would hide a prompt later
sudo -v

spin "Updating the system" sudo pacman -Syu --noconfirm base-devel git jq
show_finished_step "make sure the system is updated"

if ! command -v paru >/dev/null 2>&1; then
    spin "Installing paru" install_paru
fi
show_finished_step "make sure paru is instlled"

for pkg in "${all_packages[@]}"; do
    if spin "Installing $pkg" paru -S --needed --noconfirm --sudoloop "$pkg"; then
        show_finished_step "make sure $pkg is installed"
    else
        current_step=$((current_step + 1)) # keep the numbering in sync
        failed_pkgs+=("$pkg")
    fi
done

echo ""
show_info "Installation finished!"

if ((${#failed_pkgs[@]} > 0)); then
    show_error "Failed packages (${#failed_pkgs[@]}): ${failed_pkgs[*]}"
    exit 1
fi
