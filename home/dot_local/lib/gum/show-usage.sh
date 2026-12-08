# Usage:
#   show_usage <name> <description> <@section:content> ...
#
# Mandatory sections:
#   @usage:<syntax>           📕 Usage
#   @example:<cmd>|<desc>     💡 Example
#
# Optional sections (rendered in fixed canonical order):
#   @command:<cmd>|<desc>     ⚡ Command
#   @flag:<flag>|<desc>       🚩 Flag
#   @env:<VAR>|<desc>         🌍 Environment
#   @note:<text>              📌 Note
#
# Prints to stdout. Add >&2 when showing it after an error.
show_usage() {
    [[ -n ${ZSH_VERSION-} ]] && emulate -L bash

    local name="${1:?Missing script name for show-usage}"
    local description="${2:?Missing description for show-usage}"
    shift 2

    # Force 16-color output even when called inside scripts or subshells
    local NO_COLOR=""
    local CLICOLOR_FORCE="1"
    export NO_COLOR CLICOLOR_FORCE

    # 16-color ANSI palette
    local c_black="0" c_bright_red="9" c_bright_green="10"
    local c_bright_yellow="11" c_bright_blue="12" c_bright_magenta="13"
    local c_bright_cyan="14"

    local inner_width=64

    # Helper: renders a pill badge with balanced top/bottom and left/right padding
    _usage_pill() {
        local bg="$1"
        local text="$2"
        local left_cap right_cap body

        left_cap=$(gum style --foreground "$bg" "")
        body=$(gum style \
            --background "$bg" \
            --foreground "$c_black" \
            --bold \
            "$text")
        right_cap=$(gum style --foreground "$bg" "")

        gum join --horizontal --align center "$left_cap" "$body" "$right_cap"
    }

    # Fixed canonical sections:
    # Each section gets its own distinct 16-color highlight across badge, key, and description.
    local keys=("usage" "command" "flag" "example" "env" "note")
    local labels=("📙 Usage" "⚡ Commands" "🚩 Flags" "💡 Examples" "🌍 Environment" "📌 Notes")
    local section_colors=(
        "$c_bright_cyan"
        "$c_bright_green"
        "$c_bright_yellow"
        "$c_bright_blue"
        "$c_bright_red"
        "$c_bright_magenta"
    )

    local -A flag_cols text_cols
    local key
    for key in "${keys[@]}"; do
        flag_cols["$key"]=""
        text_cols["$key"]=""
    done

    local item tag payload
    for item in "$@"; do
        if [[ $item != @*:* ]]; then
            show_error "show_usage: invalid line '$item' (must start with @usage:, @command:, @flag:, @example:, @env:, or @note:)"
            return 1
        fi

        tag="${item%%:*}"
        tag="${tag#@}"
        payload="${item#*:}"

        case "$tag" in
        usage | command | flag | example | env | note) ;;
        *)
            show_error "show_usage: unknown section '@$tag' (allowed: ${keys[*]})"
            return 1
            ;;
        esac

        if [[ $payload == *"|"* ]]; then
            flag_cols["$tag"]+="${payload%%|*}"$'\n'
            text_cols["$tag"]+="${payload#*|}"$'\n'
        else
            flag_cols["$tag"]+="$payload"$'\n'
            text_cols["$tag"]+=$'\n'
        fi
    done

    # Enforce mandatory sections: usage and example
    local has_usage="${flag_cols[usage]//[$'\n']/}"
    local has_example="${flag_cols[example]//[$'\n']/}"
    if [[ -z $has_usage ]]; then
        show_error "show_usage: missing mandatory @usage: section for '$name'"
        return 1
    fi
    if [[ -z $has_example ]]; then
        show_error "show_usage: missing mandatory @example: section for '$name'"
        return 1
    fi

    # Centered "Help for <name>" title pill + centered plain-text description + divider
    local title_pill window_title desc_line divider
    title_pill=$(_usage_pill "$c_bright_magenta" "🤔 Help for $name")

    window_title=$(gum style \
        --align center \
        --width "$inner_width" \
        "$title_pill")

    desc_line=$(gum style \
        --align center \
        --width "$inner_width" \
        "$description")

    divider=$(gum style \
        --foreground "$c_bright_magenta" \
        --align center \
        --width "$inner_width" \
        "────────────────────────────────────────────────────────────")

    local blocks=("$window_title" "$desc_line" "$divider")
    local idx color title raw_flag raw_text flag_column text_column section

    for ((idx = 0; idx < ${#keys[@]}; idx++)); do
        key="${keys[idx]}"
        color="${section_colors[idx]}"
        raw_flag="${flag_cols["$key"]%$'\n'}"
        raw_text="${text_cols["$key"]%$'\n'}"

        # Skip empty optional sections
        [[ -z "${raw_flag//[$'\n']/}" && -z "${raw_text//[$'\n']/}" ]] && continue

        title=$(_usage_pill "$color" "${labels[idx]}")

        if [[ -n "${raw_flag//[$'\n']/}" ]]; then
            flag_column=$(printf '%s' "$raw_flag" | gum style \
                --foreground "$color" \
                --bold \
                --padding "0 3 0 2")
        else
            flag_column=" "
        fi

        if [[ -n "${raw_text//[$'\n']/}" ]]; then
            text_column=$(printf '%s' "$raw_text" | gum style \
                --foreground "$color")
        else
            text_column=" "
        fi

        section=$(gum join --horizontal --align top "$flag_column" "$text_column")
        section=$(gum join --vertical --align left "$title" "$section")
        blocks+=("$(gum style --margin "1 0 0 0" "$section")")
    done

    gum style \
        --border rounded \
        --border-foreground "$c_bright_cyan" \
        --padding "1 2" \
        "$(gum join --vertical --align left "${blocks[@]}")"
}
