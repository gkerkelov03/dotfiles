#!/usr/bin/env bash
set -euo pipefail

gum_demo() {
    show_usage "backup-notes" "Sync markdown notes to cloud storage" \
        "@usage:backup-notes <command> [flag]" \
        "@command:sync|Push and pull notes now" \
        "@flag:--dry-run|Preview changes without uploading" \
        "@flag:-h, --help|Show this help output" \
        "@example:backup-notes sync --dry-run|Test a sync safely" \
        "@env:NOTES_DIR|Override default ~/notes folder" \
        "@note:Requires rclone to be authenticated first."

    show_finished_step "Callout Hierarchy"

    echo ""
    show_info "Syncing local dotfiles with remote repository"

    show_error "Failed to connect to daemon on port 8080"
    show_warning "Cache directory exceeds 2 GB threshold"

    show_finished_step "Single-Select Menu"
    local picked
    picked=$(choose_one "Select deployment target" "Production" "Staging" "Local Preview")
    show_info "Target set to: $picked"

    show_finished_step "Multi-Select Menu"
    local picked_multi
    picked_multi=$(choose_many "Select modules to build" "Core Engine" "Wayland Bar" "Theme Daemon" "CLI Tools")
    if [[ -z "$picked_multi" ]]; then
        show_warning "No modules selected."
    else
        show_info "Building: $(echo "$picked_multi" | paste -sd ", " -)"
    fi

    show_finished_step "text input"
    local name
    name=$(input_text "What's your name?" "e.g. Ada")
    show_info "Hello, ${name:-stranger}"

    show_finished_step "Password Input"
    local secret
    secret=$(input_text --password "Enter a passphrase" "hidden while typing")
    show_info "Received ${#secret} characters"

    show_finished_step "Minimal Spinner"
    spin "Compiling assets with dynamic palette..." sleep 2
    show_info "Build finished in 2.0s"

    show_finished_step "Pill Confirmation"
    if confirm "Apply changes to active Caelestia session?"; then
        show_info "Configuration reloaded."
    else
        show_warning "Changes discarded."
    fi
}
