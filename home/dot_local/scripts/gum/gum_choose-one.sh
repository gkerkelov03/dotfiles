#!/usr/bin/env bash
set -euo pipefail

print_usage() {
    gum_show_usage "gum_choose_one" "Pick a single option from a list" \
        "@usage:gum_choose_one <header> <option> [option...]" \
        "@flag:-h, --help|Show this help output" \
        "@example:gum_choose_one \"Pick a shell\" bash fish zsh|Prompt with three options" \
        "@example:shell=\$(gum_choose_one \"Pick a shell\" bash fish zsh)|Store the selection in a variable" \
        "@env:COLOR_STEP|Color of the header and the highlighted item" \
        "@note:The selected option is printed on stdout."
}

gum_choose_one() {
    if [[ ${1-} == -h || ${1-} == --help ]]; then
        print_usage
        return 0
    fi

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
