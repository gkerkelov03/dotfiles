#!/usr/bin/env bash
set -euo pipefail

print_usage() {
    gum_show_usage "gum_confirm" "Ask a yes/no question" \
        "@usage:gum_confirm <question>" \
        "@flag:-h, --help|Show this help output" \
        "@example:gum_confirm \"Delete these files?\"|Prompt and set the exit status" \
        "@example:gum_confirm \"Continue?\" && echo \"go\"|Run a command only on yes" \
        "@env:COLOR_STEP|Color of the prompt and the selected button" \
        "@env:COLOR_MUTED|Background of the unselected button" \
        "@env:COLOR_CONTRAST|Text color on both buttons" \
        "@note:Exits 0 on yes and 1 on no."
}

gum_confirm() {
    if [[ ${1-} == -h || ${1-} == --help ]]; then
        print_usage
        return 0
    fi

    [[ $# -ge 1 ]] || {
        show_error "${FUNCNAME[0]} requires a question."
        return 1
    }
    local question="$1"

    gum confirm "$question" \
        --prompt.foreground="$COLOR_STEP" \
        --selected.background="$COLOR_STEP" \
        --selected.foreground="$COLOR_CONTRAST" \
        --unselected.background="$COLOR_MUTED" \
        --unselected.foreground="$COLOR_CONTRAST"
}
