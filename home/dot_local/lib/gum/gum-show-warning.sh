gum_show_warning() {
    local text="${1:?Missing text for show-warning}"
    gum style \
        --foreground "$COLOR_WARN" \
        --border rounded \
        --border-foreground "$COLOR_WARN" \
        --padding "0 1" \
        "⚠  Warning: $text"
}
