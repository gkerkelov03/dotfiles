#!/usr/bin/env bash
set -euo pipefail

print_usage() {
    gum_show_usage "gum_input_text" "Prompt for a line of text" \
        "@usage:gum_input_text [flag] <header> [placeholder]" \
        "@flag:-p, --password|Hide the input while typing" \
        "@flag:-d, --default <value>|Prefill the input with a value" \
        "@flag:-h, --help|Show this help output" \
        "@example:gum_input_text \"Your name\" \"Jane Doe\"|Prompt with a placeholder" \
        "@example:gum_input_text -p \"Enter a passphrase\"|Prompt with hidden input" \
        "@example:name=\$(gum_input_text -d \"sample\" \"Your name\")|Prefill and store the answer" \
        "@env:COLOR_STEP|Color of the header, prompt and cursor" \
        "@env:COLOR_MUTED|Color of the placeholder" \
        "@note:The entered text is printed on stdout." \
        "@note:Use -- to end the flags if the header starts with a dash."
}

gum_input_text() {
    local password=0
    local default=""

    while [[ ${1:-} == -* ]]; do
        case "$1" in
        -h | --help)
            print_usage
            return 0
            ;;
        -p | --password) password=1 ;;
        -d | --default)
            [[ $# -ge 2 ]] || {
                show_error "${FUNCNAME[0]} --default requires a value."
                return 1
            }
            default="$2"
            shift # extra shift: the option takes a value
            ;;
        --)
            shift
            break
            ;;
        *)
            show_error "${FUNCNAME[0]} unknown option '$1'."
            return 1
            ;;
        esac
        shift
    done

    [[ $# -ge 1 ]] || {
        show_error "${FUNCNAME[0]} requires a header."
        return 1
    }
    local header="$1"
    local placeholder="${2:-}"

    local styled_header
    styled_header=$(CLICOLOR_FORCE=1 gum style --foreground "$COLOR_STEP" --bold "❯ $header")

    local args=(
        --header="$styled_header"
        --prompt="› "
        --prompt.foreground="$COLOR_STEP"
        --cursor.foreground="$COLOR_STEP"
        --placeholder.foreground="$COLOR_MUTED"
        --placeholder="$placeholder"
    )

    [[ -n "$default" ]] && args+=(--value="$default")
    [[ $password -eq 1 ]] && args+=(--password)

    gum input "${args[@]}"
}
