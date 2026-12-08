gum_choose_many() {
    local header="${1:?Missing header for choose-multi}"

    shift
    [[ $# -eq 0 ]] && {
        echo "Error: choose-multi requires at least one option." >&2
        return 1
    }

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
