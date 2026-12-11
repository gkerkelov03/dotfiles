#!/usr/bin/env bash
set -euo pipefail

source "$HOME/dotfiles/home/dot_local/bin/executable_gum-helper"
reproduce_qwesty_folder_path=${BASH_SOURCE[0]%/*}

init_steps 11

# type the password once; the spinner would hide a prompt later
sudo -v

#cleanup the .config folder because some random apps put some random stuff in there when installed
rm -rf ~/.config/*
show_finished_step "clean up the .config folder"

# apply the dotfiles first so our caelestia cli and shell configs are in place otherwise caelestia is gonna put a bunch of bullshit in the .config folder
spin "Applying the dotfiles" chezmoi --source ~/dotfiles init --apply
show_finished_step "apply the dotfiles"

spin "Installing caelestia" "$reproduce_qwesty_folder_path/install-caelestia.sh"
show_finished_step "install caelestia"

spin "Setting up the home folders" "$reproduce_qwesty_folder_path/setup-home-folders.sh"
show_finished_step "set up the home folders"

spin "Setting up greetd and airlock" "$reproduce_qwesty_folder_path/setup-greetd-and-airlock.sh"
show_finished_step "set up greetd and airlock"

#Install latest version of the fish plugins and configure the prompt for the fish shell (tide)
spin "Installing the fish plugins" fish -c 'fisher update && configure-tide'
show_finished_step "install the fish plugins and configure tide"

#Install the exact version of the yazi plugins(commit hash) pinned in /yazi/package.toml
spin "Installing the yazi plugins" ya pkg install
show_finished_step "install the yazi plugins"

#Install the latest Arch ISO straight into libvirt's folder (QEMU can read it there)
spin "Downloading the latest Arch ISO" sudo wget -O /var/lib/libvirt/images/arch.iso https://geo.mirror.pkgbuild.com/iso/latest/archlinux-x86_64.iso
show_finished_step "download the latest Arch ISO"

"$reproduce_qwesty_folder_path/create-arch-vm-in-virt-manager.sh"
show_finished_step "create the Arch VM in virt-manager"

#Make fish the default shell. It takes effect on your next login. The current shell session is unchanged
chsh -s /bin/fish
show_finished_step "make fish the default shell"

#Setup shell integration for worktrunk mainly for autocompletions and for wt switch <branch> to be able to cd into the branche's directory, which is done by just putting a wrapper function wt.fish into fish/functions
wt config shell install fish --yes

#the service that updates the db of the locate command (plocate package)
sudo systemctl enable --now plocate-updatedb.timer

#the service that needs to be running so tools that expect docker can work with podman seamlessly
systemctl --user enable --now podman.socket

#the libvirt daemon that receives requests from tools like virt-manager and carries them out
sudo systemctl enable --now libvirtd

#autostart libvirt's default network so that the VMs can get an IP address from the DHCP server that libvirt runs
sudo virsh net-autostart default

#the service that starts the ssh-agent
systemctl --user enable --now ssh-agent.service

sudo systemctl enable --now tailscaled
sudo tailscale set --operator=$USER

show_finished_step "enable the necessary systemd services"
echo ""
show_info "Successfully reproduced the qwesty environment. Please log out and log back in to apply the changes."
