gum_show_error() {
    local text="${1:?Missing error message for show-error}"
    gum style \
        --foreground "$COLOR_ERR" \
        --border double \
        --border-foreground "$COLOR_ERR" \
        --padding "0 1" \
        --bold \
        "✖  Error: $text" >&2
}
