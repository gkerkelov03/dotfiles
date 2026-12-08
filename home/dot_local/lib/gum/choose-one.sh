choose_one() {
    local header="${1:?Missing header for choose}"

    shift
    [[ $# -eq 0 ]] && {
        show_error "choose-one requires at least one option." >&2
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
