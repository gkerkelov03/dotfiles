spin() {
    local title="${1:?Missing title for spin}"
    shift

    [[ $# -eq 0 ]] && {
        show_error "Spinner requires a command."
        return 1
    }

    gum spin \
        --spinner points \
        --spinner.foreground="$COLOR_STEP" \
        --title.foreground="$COLOR_INFO" \
        --title " $title" \
        -- "$@"
}
