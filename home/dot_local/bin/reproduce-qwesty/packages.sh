#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -eq 0 ]]; then
    gum-helper show-error "Do not run this script as root."
    exit 1
fi

step=0
packages_file="$HOME/dotfiles/qwesty/packages.json"
failed_pkgs=()

sudo -v
gum-helper spin "Updating the system with paru -Syu" \
    sudo pacman -Syu --needed --noconfirm base-devel git jq

step=$((step + 1))
gum-helper show-step "Step $step: update the system with paru -Syu"

install_paru() {
    local tmp rc
    tmp=$(mktemp -d) || return 1

    git clone --depth=1 https://aur.archlinux.org/paru.git "$tmp/paru" &&
        (cd "$tmp/paru" && makepkg -si --noconfirm)
    rc=$?

    rm -rf "$tmp"
    return $rc
}

export -f install_paru

# Install paru if not already installed
if ! command -v paru >/dev/null 2>&1; then
    sudo -v
    gum-helper spin "Installing paru" install_paru
fi

step=$((step + 1))
gum-helper show-step "Step: $step make sure paru is installed"

# Install all packages from the packages.json file
mapfile -t pkgs < <(jq -r '.[] | keys_unsorted[] | select(length > 0)' "$packages_file")

for pkg in "${pkgs[@]}"; do

    if ! gum-helper spin "Installing $pkg" paru -S --needed --noconfirm "$pkg"; then
        failed_pkgs+=("$pkg")
    fi

    step=$((step + 1))
    gum-helper show-step "Step $step: try to install package $pkg"
done

# Report the results
gum-helper show-info "Installation finished!"
if ((${#failed_pkgs[@]} > 0)); then
    gum-helper show-error "Failed packages (${#failed_pkgs[@]}): ${failed_pkgs[*]}"
fi
