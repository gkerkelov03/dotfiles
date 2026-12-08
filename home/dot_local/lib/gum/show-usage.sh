# Usage:
#   show_usage <name> <description> <@section:content> ...
#
# Mandatory: @usage:<syntax>, @example:<cmd>|<desc>
# Optional:  @command:<cmd>|<desc>, @flag:<flag>|<desc>, @env:<VAR>|<desc>, @note:<text>
show_usage() {
    [[ -z ${1-} ]] && {
        show_error "show_usage: missing script name"
        return 1
    }
    [[ -z ${2-} ]] && {
        show_error "show_usage: missing description"
        return 1
    }

    local name="$1" description="$2" w=64
    shift 2

    local NO_COLOR="" CLICOLOR_FORCE="1"
    export NO_COLOR CLICOLOR_FORCE

    local keys=("usage" "command" "flag" "example" "env" "note")
    local labels=("📙 Usage" "⚡ Commands" "🚩 Flags" "💡 Examples" "🌍 Environment" "📌 Notes")
    local colors=("14" "10" "11" "12" "9" "13")

    local -A left right
    local k
    for k in "${keys[@]}"; do
        left["$k"]=""
        right["$k"]=""
    done

    local arg tag rest
    for arg in "$@"; do
        [[ $arg != @*:* ]] && {
            show_error "show_usage: invalid line '$arg'"
            return 1
        }
        tag="${arg#@}"
        tag="${tag%%:*}"
        rest="${arg#*:}"
        [[ -n ${left["$tag"]+x} ]] || {
            show_error "show_usage: unknown section '@$tag'"
            return 1
        }

        if [[ $rest == *"|"* ]]; then
            left["$tag"]+="${rest%%|*}"$'\n'
            right["$tag"]+="${rest#*|}"$'\n'
        else
            left["$tag"]+="$rest"$'\n'
            right["$tag"]+=$'\n'
        fi
    done

    [[ -z ${left[usage]//[$'\n']/} ]] && {
        show_error "show_usage: missing @usage for '$name'"
        return 1
    }
    [[ -z ${left[example]//[$'\n']/} ]] && {
        show_error "show_usage: missing @example for '$name'"
        return 1
    }

    _pill() {
        local bg="$1" text="$2"
        gum join --horizontal --align center \
            "$(gum style --foreground "$bg" "")" \
            "$(gum style --background "$bg" --foreground "0" --bold " $text ")" \
            "$(gum style --foreground "$bg" "")"
    }

    local header
    header=$(gum join --vertical --align center \
        "$(_pill "13" "🤔 Help for $name")" \
        "$(gum style --width "$w" --align center "$description")" \
        "$(gum style --foreground "13" --width "$w" --align center "────────────────────────────────────────────────────────────")")

    local body_parts=("$header")
    local i c l r l_box r_box sec

    for ((i = 0; i < ${#keys[@]}; i++)); do
        k="${keys[i]}"
        c="${colors[i]}"
        l="${left["$k"]%$'\n'}"
        r="${right["$k"]%$'\n'}"
        [[ -z "${l//[$'\n']/}${r//[$'\n']/}" ]] && continue

        l_box=" "
        r_box=" "
        [[ -n "${l//[$'\n']/}" ]] && l_box=$(printf '%s' "$l" | gum style --foreground "$c" --bold --padding "0 3 0 2")
        [[ -n "${r//[$'\n']/}" ]] && r_box=$(printf '%s' "$r" | gum style --foreground "$c")

        sec=$(gum join --vertical --align left \
            "$(_pill "$c" "${labels[i]}")" \
            "$(gum join --horizontal --align top "$l_box" "$r_box")")
        body_parts+=("$(gum style --margin "1 0 0 0" "$sec")")
    done

    gum style --border rounded --border-foreground "14" --padding "1 2" \
        "$(gum join --vertical --align left "${body_parts[@]}")"
}
