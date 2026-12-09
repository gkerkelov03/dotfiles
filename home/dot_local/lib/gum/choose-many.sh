choose_many() {
    local header="${1:-}"
    if [[ -z $header ]]; then
        show_error "${FUNCNAME[0]} requires a header."
        return 1
    fi
    shift

    if (($# == 0)); then
        show_error "${FUNCNAME[0]} requires at least one option."
        return 1
    fi

    local title hint styled_header
    title=$(CLICOLOR_FORCE=1 gum style --foreground "$COLOR_STEP" --bold "❯ $header")
    hint=$(CLICOLOR_FORCE=1 gum style --foreground "$COLOR_MUTED" " (tab to choose, enter to confirm)")
    styled_header=$(gum join --horizontal "$title" "$hint")

    gum choose "$@" \
        --no-limit \
        --header="$styled_header" \
        --cursor="› " \
        --cursor-prefix="○ " \
        --selected-prefix="◉ " \
        --unselected-prefix="○ " \
        --cursor.foreground="$COLOR_STEP" \
        --selected.foreground="$COLOR_STEP" \
        --selected.bold
}
