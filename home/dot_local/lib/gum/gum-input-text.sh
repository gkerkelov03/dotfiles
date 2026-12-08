# Usage:
#   gum_input_text [-p|--password] [-d|--default <value>] <header> [placeholder]
#   gum_input_text -p -d "sample" "Enter a passphrase" "hidden while typing"
#   gum_input_text -d "sample" -p "Enter a passphrase" "hidden while typing"
gum_input_text() {
    local password=0
    local default=""

    while [[ ${1:-} == -* ]]; do
        case "$1" in
        -p | --password) password=1 ;;
        -d | --default)
            default="${2:?Missing value for --default}"
            shift # extra shift: the option takes a value
            ;;
        --)
            shift
            break
            ;;
        *)
            echo "Error: input: unknown option '$1'." >&2
            return 1
            ;;
        esac
        shift
    done

    local header="${1:?Missing header for input}"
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
