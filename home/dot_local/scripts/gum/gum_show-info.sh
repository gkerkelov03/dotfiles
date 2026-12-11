#!/usr/bin/env bash
set -euo pipefail

print_usage() {
    gum_show_usage "show_info" "Print an info message with an INFO badge" \
        "@usage:show_info <text>" \
        "@flag:-h, --help|Show this help output" \
        "@example:show_info \"Syncing notes\"|Print a single info line" \
        "@example:show_info \"Found \${#files[@]} files\"|Include a variable in the text" \
        "@env:COLOR_INFO|Color of the badge and the text" \
        "@env:COLOR_CONTRAST|Text color inside the badge" \
        "@note:The message is printed on stdout."
}

show_info() {
    if [[ ${1-} == -h || ${1-} == --help ]]; then
        print_usage
        return 0
    fi

    [[ $# -ge 1 ]] || {
        show_error "${FUNCNAME[0]} requires text."
        return 1
    }
    local text="$1"

    printf '\e[1;48;5;%s;38;5;%sm ℹ INFO \e[0m\e[38;5;%sm %s \e[0m\n' \
        "$COLOR_INFO" "$COLOR_CONTRAST" \
        "$COLOR_INFO" "$text"
}
