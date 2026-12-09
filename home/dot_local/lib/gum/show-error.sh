show_error() {
    [[ $# -ge 1 ]] || {
        _show_error_box "${FUNCNAME[0]} requires an error message."
        return 1
    }

    _show_error_box "$1"
}

_show_error_box() {
    gum style \
        --foreground "$COLOR_ERR" \
        --border rounded \
        --border-foreground "$COLOR_ERR" \
        --padding "0 1" \
        --bold \
        "✖  Error: $1" >&2
}
