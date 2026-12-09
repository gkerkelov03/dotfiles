show_warning() {
    [[ $# -ge 1 ]] || {
        show_error "${FUNCNAME[0]} requires text."
        return 1
    }
    local text="$1"

    gum style \
        --foreground "$COLOR_WARN" \
        --border rounded \
        --border-foreground "$COLOR_WARN" \
        --padding "0 1" \
        "⚠  Warning: $text"
}
