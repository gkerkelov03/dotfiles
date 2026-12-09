# input_text [-p|--password] [-d|--default <value>] <header> [placeholder]
# input_text -p -d "sample" "Enter a passphrase" "hidden while typing"
# input_text -d "sample" -p "Enter a passphrase" "hidden while typing"

input_text() {
    local password=0
    local default=""

    while [[ ${1:-} == -* ]]; do
        case "$1" in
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
