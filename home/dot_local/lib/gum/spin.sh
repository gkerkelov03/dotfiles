spin() {
    [[ $# -ge 1 ]] || {
        show_error "${FUNCNAME[0]} requires a title."
        return 1
    }
    local title="$1"
    shift

    [[ $# -ge 1 ]] || {
        show_error "${FUNCNAME[0]} requires a command."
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
