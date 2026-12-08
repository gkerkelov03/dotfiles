# Usage:
#   show_usage <name> <description> <@section:content> ...
#
# Mandatory: @usage:<syntax>, @example:<cmd>|<desc>
# Optional:  @command:<cmd>|<desc>, @flag:<flag>|<desc>, @env:<VAR>|<desc>, @note:<text>
show_usage() {
    if [[ -z ${1-} ]]; then
        show_error "show_usage: missing script name"
        return 1
    fi
    if [[ -z ${2-} ]]; then
        show_error "show_usage: missing description"
        return 1
    fi

    local name="$1"
    local description="$2"
    shift 2

    local NO_COLOR="" CLICOLOR_FORCE="1"
    export NO_COLOR CLICOLOR_FORCE

    # 16-color ANSI codes: 0=black, 9=bright-red, 10=bright-green,
    # 11=bright-yellow, 12=bright-blue, 13=bright-magenta, 14=bright-cyan
    local w=64
    local keys=("usage" "command" "flag" "example" "env" "note")
    local labels=("📙 Usage" "⚡ Commands" "🚩 Flags" "💡 Examples" "🌍 Environment" "📌 Notes")
    local colors=("14" "10" "11" "12" "9" "13")

    local -A left_col right_col
    local k
    for k in "${keys[@]}"; do
        left_col["$k"]=""
        right_col["$k"]=""
    done

    _pill() {
        local bg="$1" text="$2"
        gum join --horizontal --align center \
            "$(gum style --foreground "$bg" "")" \
            "$(gum style --background "$bg" --foreground "0" --bold "$text")" \
            "$(gum style --foreground "$bg" "")"
    }

    local arg tag rest
    for arg in "$@"; do
        [[ $arg != @*:* ]] && {
            show_error "show_usage: invalid line '$arg'"
            return 1
        }
        tag="${arg#@}"
        tag="${tag%%:*}"
        rest="${arg#*:}"
        [[ -n ${left_col["$tag"]+x} ]] || {
            show_error "show_usage: unknown section '@$tag'"
            return 1
        }

        if [[ $rest == *"|"* ]]; then
            left_col["$tag"]+="${rest%%|*}"$'\n'
            right_col["$tag"]+="${rest#*|}"$'\n'
        else
            left_col["$tag"]+="$rest"$'\n'
            right_col["$tag"]+=$'\n'
        fi
    done

    [[ -z ${left_col[usage]//[$'\n']/} ]] && {
        show_error "show_usage: missing @usage for '$name'"
        return 1
    }
    [[ -z ${left_col[example]//[$'\n']/} ]] && {
        show_error "show_usage: missing @example for '$name'"
        return 1
    }

    local blocks=(
        "$(gum style --align center --width "$w" "$(_pill "13" "🤔 Help for $name")")"
        "$(gum style --align center --width "$w" "$description")"
        "$(gum style --foreground "13" --align center --width "$w" "────────────────────────────────────────────────────────────")"
    )

    local i l r l_styled r_styled sec
    for ((i = 0; i < ${#keys[@]}; i++)); do
        k="${keys[i]}"
        l="${left_col["$k"]%$'\n'}"
        r="${right_col["$k"]%$'\n'}"
        [[ -z "${l//[$'\n']/}${r//[$'\n']/}" ]] && continue

        l_styled=" "
        r_styled=" "
        [[ -n "${l//[$'\n']/}" ]] && l_styled=$(printf '%s' "$l" | gum style --foreground "${colors[i]}" --bold --padding "0 3 0 2")
        [[ -n "${r//[$'\n']/}" ]] && r_styled=$(printf '%s' "$r" | gum style --foreground "${colors[i]}")

        sec=$(gum join --vertical --align left \
            "$(_pill "${colors[i]}" "${labels[i]}")" \
            "$(gum join --horizontal --align top "$l_styled" "$r_styled")")
        blocks+=("$(gum style --margin "1 0 0 0" "$sec")")
    done

    gum style --border rounded --border-foreground "14" --padding "1 2" \
        "$(gum join --vertical --align left "${blocks[@]}")"
}
