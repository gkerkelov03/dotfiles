#!/usr/bin/env bash
set -euo pipefail

print_usage() {
    gum_show_usage "gum_show_warning" "Print a warning message in a boxed frame" \
        "@usage:gum_show_warning <text>" \
        "@flag:-h, --help|Show this help output" \
        "@example:gum_show_warning \"Config file is missing\"|Show a single warning" \
        "@example:gum_show_warning \"Found \${#files[@]} stale files\"|Include a variable in the text" \
        "@env:COLOR_WARN|Color of the text and the border" \
        "@note:The box is printed on stdout, unlike gum_show_error which uses stderr."
}

gum_show_warning() {
    if [[ ${1-} == -h || ${1-} == --help ]]; then
        print_usage
        return 0
    fi

    [[ $# -ge 1 ]] || {
        show_error "${FUNCNAME[0]} requires text."
        return 1
    }
    local text="$1"

    gum style \
        --foreground "$COLOR_WARN" \
        --border rounded \
        --border-foreground "$COLOR_WARN" \
        --padding "0 1" \
        "⚠  Warning: $text"
}
