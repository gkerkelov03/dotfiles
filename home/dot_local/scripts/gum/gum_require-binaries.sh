#!/usr/bin/env bash
set -euo pipefail

print_usage() {
    gum_show_usage "gum_require_binaries" "Check that binaries are reachable in PATH" \
        "@usage:gum_require_binaries <binary> [binary...]" \
        "@flag:-h, --help|Show this help output" \
        "@example:gum_require_binaries gum jq|Check two binaries at once" \
        "@example:gum_require_binaries git curl || exit 1|Abort a script when any are missing" \
        "@note:All missing binaries are reported in a single error." \
        "@note:Exits 0 when all are found and 1 otherwise."
}

gum_require_binaries() {
    if [[ ${1-} == -h || ${1-} == --help ]]; then
        print_usage
        return 0
    fi

    if [[ $# -eq 0 ]]; then
        show_error "${FUNCNAME[0]} needs at least one binary name."
        return 1
    fi

    local missing=()
    local bin

    for bin in "$@"; do
        if ! command -v "$bin" &>/dev/null; then
            missing+=("$bin")
        fi
    done

    if [[ ${#missing[@]} -gt 0 ]]; then
        show_error "Missing binaries from PATH (${#missing[@]}): ${missing[*]}"
        return 1
    fi
}
