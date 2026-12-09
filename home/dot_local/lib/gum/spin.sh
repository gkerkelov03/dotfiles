spin() {
    local title="${1:?Missing title for spin}"
    shift

    [[ $# -eq 0 ]] && {
        show_error "Spinner requires a command."
        return 1
    }

    local -a cmd=("$@")

    if [[ $(type -t "$1") == function ]]; then
        # gum can only exec binaries, so run bash functions in a child bash
        export -f "$1"
        cmd=(bash -c '"$@"' _ "$@")
    fi

    gum spin \
        --spinner points \
        --spinner.foreground="$COLOR_STEP" \
        --title.foreground="$COLOR_INFO" \
        --title " $title" \
        -- "${cmd[@]}"
}
