#!/usr/bin/env bash
set -euo pipefail

# Standard 16-color ANSI indices (0-15) — dynamically controlled by Caelestia / terminal theme
COLOR_STEP="5"     # Magenta
COLOR_INFO="4"     # Blue
COLOR_WARN="3"     # Yellow
COLOR_ERR="1"      # Red
COLOR_MUTED="8"    # Bright Black / Gray (for subtle dividers & hints)
COLOR_CONTRAST="0" # Dark background contrast for text inside colored badges

require_binaries() {
    if [[ $# -eq 0 ]]; then
        echo "Error: require-binaries needs at least one binary name." >&2
        exit 1
    fi

    local missing=()
    local bin
    for bin in "$@"; do
        if ! command -v "$bin" &>/dev/null; then
            missing+=("$bin")
        fi
    done

    if [[ ${#missing[@]} -gt 0 ]]; then
        local item
        for item in "${missing[@]}"; do
            echo "Error: '$item' is not reachable in PATH." >&2
        done
        exit 1
    fi
}

show_step() {
    local text="${1:?Missing text for show-step}"
    echo ""
    local bar title
    bar=$(CLICOLOR_FORCE=1 gum style --foreground "$COLOR_STEP" --bold "┃")
    title=$(CLICOLOR_FORCE=1 gum style --foreground "$COLOR_STEP" --bold --padding "0 1" "▶ $text")

    gum join --horizontal --align center "$bar" "$title"
}

show_info() {
    local text="${1:?Missing text for show-info}"
    local badge body
    badge=$(CLICOLOR_FORCE=1 gum style \
        --background "$COLOR_INFO" \
        --foreground "$COLOR_CONTRAST" \
        --bold \
        --padding "0 1" \
        "ℹ INFO")

    body=$(CLICOLOR_FORCE=1 gum style \
        --foreground "$COLOR_INFO" \
        --padding "0 1" \
        "$text")

    gum join --horizontal --align center "$badge" "$body"
}

show_warning() {
    local text="${1:?Missing text for show-warning}"
    gum style \
        --foreground "$COLOR_WARN" \
        --border rounded \
        --border-foreground "$COLOR_WARN" \
        --padding "0 1" \
        "⚠  Warning: $text"
}

show_error() {
    local text="${1:?Missing error message parameter for show-error in gum-helper.sh}"
    gum style \
        --foreground "$COLOR_ERR" \
        --border double \
        --border-foreground "$COLOR_ERR" \
        --padding "0 1" \
        --bold \
        "✖  Error: $text" >&2
}

confirm_action() {
    local question="${1:?Missing question for confirm}"
    gum confirm "$question" \
        --prompt.foreground="$COLOR_STEP" \
        --selected.background="$COLOR_STEP" \
        --selected.foreground="$COLOR_CONTRAST" \
        --unselected.background="$COLOR_MUTED" \
        --unselected.foreground="$COLOR_CONTRAST"
}

choose_one() {
    local header="${1:?Missing header for choose}"
    shift
    [[ $# -eq 0 ]] && {
        echo "Error: choose requires at least one option." >&2
        exit 1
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

choose_many() {
    local header="${1:?Missing header for choose-multi}"
    shift
    [[ $# -eq 0 ]] && {
        echo "Error: choose-multi requires at least one option." >&2
        exit 1
    }

    local title hint styled_header
    title=$(CLICOLOR_FORCE=1 gum style --foreground "$COLOR_STEP" --bold "❯ $header")
    hint=$(CLICOLOR_FORCE=1 gum style --foreground "$COLOR_MUTED" " (tab to choose, enter to confirm)")
    styled_header=$(gum join --horizontal "$title" "$hint")

    gum choose "$@" \
        --no-limit \
        --header="$styled_header" \
        --cursor="› " \
        --cursor-prefix="○ " \
        --selected-prefix="◉ " \
        --unselected-prefix="○ " \
        --cursor.foreground="$COLOR_STEP" \
        --selected.foreground="$COLOR_STEP" \
        --selected.bold
}

# Usage:
#   gum-helper input [-p|--password] [-d|--default <value>] <header> [placeholder]
#   gum-helper input -p -d "hunter2" "Enter a passphrase" "hidden while typing"
#   gum-helper input -d "hunter2" -p "Enter a passphrase" "hidden while typing"
input_text() {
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
            exit 1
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

spin_task() {
    local title="${1:?Missing title for spin}"
    shift
    [[ $# -eq 0 ]] && {
        echo "Error: spin requires a command." >&2
        exit 1
    }

    gum spin \
        --spinner points \
        --spinner.foreground="$COLOR_STEP" \
        --title.foreground="$COLOR_INFO" \
        --title " $title" \
        -- "$@"
}

run_demo() {
    show_step "1/7 Callout Hierarchy"
    show_info "Syncing local dotfiles with remote repository"
    show_warning "Cache directory exceeds 2 GB threshold"
    show_error "Failed to connect to daemon on port 8080"

    show_step "2/7 Single-Select Menu"
    local picked
    picked=$(choose_one "Select deployment target" "Production" "Staging" "Local Preview")
    show_info "Target set to: $picked"

    show_step "3/7 Multi-Select Menu"
    local picked_multi
    picked_multi=$(choose_many "Select modules to build" "Core Engine" "Wayland Bar" "Theme Daemon" "CLI Tools")
    if [[ -z "$picked_multi" ]]; then
        show_warning "No modules selected."
    else
        show_info "Building: $(echo "$picked_multi" | paste -sd ", " -)"
    fi

    show_step "4/7 Text Input"
    local name
    name=$(input_text "What's your name?" "e.g. Ada")
    show_info "Hello, ${name:-stranger}"

    show_step "5/7 Password Input"
    local secret
    secret=$(input_text --password "Enter a passphrase" "hidden while typing")
    show_info "Received ${#secret} characters"

    show_step "6/7 Minimal Spinner"
    spin_task "Compiling assets with dynamic palette..." sleep 2
    show_info "Build finished in 2.0s"

    show_step "7/7 Pill Confirmation"
    if confirm_action "Apply changes to active Caelestia session?"; then
        show_info "Configuration reloaded."
    else
        show_warning "Changes discarded."
    fi
}

print_usage() {
    cat <<EOF
Usage: gum-helper <command> [args...]

Commands:
  show-step <text>              Display a major workflow step
  show-info <text>              Display a borderless informational badge
  show-warning <text>           Display a bordered warning callout
  show-error <text>             Display a double-bordered error callout (to stderr)
  confirm <question>            Ask a yes/no question (returns 0 or 1)
  choose <header> <opt...>      Single-select menu (prints choice to stdout)
  choose-multi <header> <opt..> Multi-select menu (prints choices to stdout)
  input [-p|--password] [-d|--default <val>] <header> [placeholder]
                                Prompt for a line of text (prints to stdout);
                                -p hides the typed characters
  spin <title> <cmd> [args...]  Run a command behind a spinner
  require-binaries <cmd...>              Verify required binaries exist in PATH
  demo                          Run an interactive visual & functional demo
EOF
}

dispatch() {
    local cmd="${1:-}"
    if [[ -z "$cmd" ]]; then
        print_usage >&2
        exit 1
    fi
    shift

    case "$cmd" in
    show-step) show_step "$@" ;;
    show-info) show_info "$@" ;;
    show-warning) show_warning "$@" ;;
    show-error) show_error "$@" ;;
    confirm) confirm_action "$@" ;;
    choose) choose_one "$@" ;;
    choose-multi) choose_many "$@" ;;
    input) input_text "$@" ;;
    spin) spin_task "$@" ;;
    require-binaries) require_binaries "$@" ;;
    demo) run_demo ;;
    -h | --help | help) print_usage ;;
    *)
        echo "Unknown command: $cmd" >&2
        print_usage >&2
        exit 1
        ;;
    esac
}

main() {
    dispatch "$@"
}

main "$@"
