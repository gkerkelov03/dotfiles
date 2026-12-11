#!/usr/bin/env bash
set -euo pipefail

print_usage() {
    gum_show_usage "gum_spin" "Show a spinner while a command runs" \
        "@usage:gum_spin <title> <command> [args...]" \
        "@flag:-h, --help|Show this help output" \
        "@example:gum_spin \"Updating\" sudo pacman -Syu|Spin while a binary runs" \
        "@example:gum_spin \"Syncing\" my_function arg1|Spin while a bash function runs" \
        "@env:COLOR_STEP|Color of the spinner" \
        "@env:COLOR_INFO|Color of the title" \
        "@note:Bash functions run in a child bash, so they can't change variables in your shell." \
        "@note:The command's output is hidden unless gum shows it, and its exit status is returned."
}

gum_spin() {
    if [[ ${1-} == -h || ${1-} == --help ]]; then
        print_usage
        return 0
    fi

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
