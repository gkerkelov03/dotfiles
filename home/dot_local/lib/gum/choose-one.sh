choose_one() {
    [[ $# -ge 1 ]] || {
        show_error "${FUNCNAME[0]} requires a header."
        return 1
    }
    local header="$1"
    shift

    [[ $# -ge 1 ]] || {
        show_error "${FUNCNAME[0]} requires at least one option."
        return 1
    }

    local styled_header
    styled_header=$(CLICOLOR_FORCE=1 gum style --foreground "$COLOR_STEP" --bold "❯ $header")

    gum choose "$@" \
        --header="$styled_header" \
        --cursor="› " \
        --cursor.foreground="$COLOR_STEP" \
        --selected.foreground="$COLOR_STEP" \
        --selected.bold
}
