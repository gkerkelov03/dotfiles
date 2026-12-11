#!/usr/bin/env bash
set -euo pipefail

print_usage() {
    gum_show_usage "gum_choose_many" "Pick one or more options from a list" \
        "@usage:gum_choose_many <header> <option> [option...]" \
        "@flag:-h, --help|Show this help output" \
        "@example:gum_choose_many \"Pick toppings\" cheese ham olives|Prompt with three options" \
        "@example:mapfile -t picked < <(gum_choose_many \"Pick\" a b c)|Store the selection in an array" \
        "@env:COLOR_STEP|Color of the header and the selected items" \
        "@env:COLOR_MUTED|Color of the key hint next to the header" \
        "@note:Selected options are printed one per line." \
        "@note:Tab toggles an option, enter confirms."
}

gum_choose_many() {
    if [[ ${1-} == -h || ${1-} == --help ]]; then
        print_usage
        return 0
    fi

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
