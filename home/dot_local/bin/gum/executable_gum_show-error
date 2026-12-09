#!/usr/bin/env bash
set -euo pipefail

print_usage() {
    gum_show_usage "gum_show_error" "Print an error message in a red box" \
        "@usage:gum_show_error <message>" \
        "@flag:-h, --help|Show this help output" \
        "@example:gum_show_error \"Config file not found\"|Show a single error" \
        "@example:[[ -f \$file ]] || gum_show_error \"Missing \$file\"|Report a failed check" \
        "@env:COLOR_ERR|Color of the text and the border" \
        "@note:The box is printed on stderr, not stdout."
}

gum_show_error() {
    if [[ ${1-} == -h || ${1-} == --help ]]; then
        print_usage
        return 0
    fi

    [[ $# -ge 1 ]] || {
        _show_error_box "${FUNCNAME[0]} requires an error message."
        return 1
    }

    _show_error_box "$1"
}

_show_error_box() {
    gum style \
        --foreground "$COLOR_ERR" \
        --border rounded \
        --border-foreground "$COLOR_ERR" \
        --padding "0 1" \
        --bold \
        "✖  Error: $1" >&2
}
