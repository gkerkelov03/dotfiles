demo() {
    gum-helper show-usage "examle-usage" "Two-way example sync of example ~/sync with Google Drive" \
        "## Usage" \
        "google-drive-sync [--sync | --setup]" \
        "## Options" \
        "--sync|Sync now" \
        "--setup|First-time setup or repair" \
        "## Examples" \
        "google-drive-sync --sync|Run a sync without the menu"

    show_step "1/7 Callout Hierarchy"
    show_info "Syncing local dotfiles with remote repository"
    show_warning "Cache directory exceeds 2 GB threshold"
    show_error "Failed to connect to daemon on port 8080"

    show_step "2/7 Single-Select Menu"
    local picked
    picked=$(choose_one "Select deployment target" "Production" "Staging" "Local Preview")
    show_info "Target set to: $picked"

    show_step "3/7 Multi-Select Menu"
    local picked_multi
    picked_multi=$(choose_many "Select modules to build" "Core Engine" "Wayland Bar" "Theme Daemon" "CLI Tools")
    if [[ -z "$picked_multi" ]]; then
        show_warning "No modules selected."
    else
        show_info "Building: $(echo "$picked_multi" | paste -sd ", " -)"
    fi

    show_step "4/7 Text Input"
    local name
    name=$(input_text "What's your name?" "e.g. Ada")
    show_info "Hello, ${name:-stranger}"

    show_step "5/7 Password Input"
    local secret
    secret=$(input_text --password "Enter a passphrase" "hidden while typing")
    show_info "Received ${#secret} characters"

    show_step "6/7 Minimal Spinner"
    spin_task "Compiling assets with dynamic palette..." sleep 2
    show_info "Build finished in 2.0s"

    show_step "7/7 Pill Confirmation"
    if confirm_action "Apply changes to active Caelestia session?"; then
        show_info "Configuration reloaded."
    else
        show_warning "Changes discarded."
    fi
}
