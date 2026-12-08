# Usage:
#   show_usage <name> <description> <@section:content> ...
#
# Mandatory: @usage:<syntax>, @example:<cmd>|<desc>
# Optional:  @command:<cmd>|<desc>, @flag:<flag>|<desc>, @env:<VAR>|<desc>, @note:<text>

# Example:
# gum-helper show-usage "backup-notes" "Sync markdown notes to cloud storage" \
#             "@usage:backup-notes <command> [flag]" \
#             "@command:sync|Push and pull notes now" \
#             "@flag:--dry-run|Preview changes without uploading" \
#             "@flag:-h, --help|Show this help output" \
#             "@example:backup-notes sync --dry-run|Test a sync safely" \
#             "@env:NOTES_DIR|Override default ~/notes folder" \
#             "@note:Requires rclone to be authenticated first."

show_usage() {
    [[ -z ${1-} ]] && {
        show_error "show_usage: missing script name"
        return 1
    }
    [[ -z ${2-} ]] && {
        show_error "show_usage: missing description"
        return 1
    }

    local name="$1" description="$2"
    shift 2

    local cols w
    cols=${COLUMNS:-$(tput cols 2>/dev/null)}
    [[ $cols =~ ^[0-9]+$ ]] || cols=80
    w=$((cols - 6))
    ((w < 40)) && w=40 # don't let it get unreadably narrow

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

    _fg() {
        local c="$1"
        ((c < 8)) && printf '\033[%dm' "$((30 + c))" || printf '\033[%dm' "$((82 + c))"
    }
    _bg() {
        local c="$1"
        ((c < 8)) && printf '\033[%dm' "$((40 + c))" || printf '\033[%dm' "$((92 + c))"
    }
    _pill() {
        local c="$1" t="$2"
        printf '%s\033[0m%s\033[30m\033[1m %s \033[0m%s\033[0m' \
            "$(_fg "$c")" "$(_bg "$c")" "$t" "$(_fg "$c")"
    }

    # Estimate terminal column width while ignoring ANSI SGR escape sequences
    _vis_len() {
        local s="$1" plain ch code len=0
        plain=$(printf '%s' "$s" | sed -E $'s/\x1b\\[[0-9;]*m//g')
        local i
        for ((i = 0; i < ${#plain}; i++)); do
            ch="${plain:i:1}"
            printf -v code '%d' "'$ch" 2>/dev/null || code=0
            # Treat non-ASCII / supplementary glyphs (like emojis and powerline caps) as width 2 or 1
            if ((code > 127)); then
                case "$ch" in
                 |  | ─ | │ | ╭ | ╮ | ╰ | ╯) ((len += 1)) ;;
                *) ((len += 2)) ;;
                esac
            else
                ((len += 1))
            fi
        done
        printf '%d' "$len"
    }

    local -a inner=()
    local title_pill title_vis pad_l
    title_pill=$(_pill "13" "🤔 Help for $name")
    title_vis=$(_vis_len "$title_pill")
    pad_l=$(((w - title_vis) / 2))
    ((pad_l < 0)) && pad_l=0
    inner+=("$(printf '%*s%s' "$pad_l" "" "$title_pill")")

    local desc_vis desc_pad
    desc_vis=$(_vis_len "$description")
    desc_pad=$(((w - desc_vis) / 2))
    ((desc_pad < 0)) && desc_pad=0
    inner+=("$(printf '%*s%s' "$desc_pad" "" "$description")")

    local rule=""
    printf -v rule '%.0s─' $(seq 1 "$w")
    inner+=("$(printf '%s%s\033[0m' "$(_fg 13)" "$rule")")

    local i c l r l_item r_item row
    local -a l_lines r_lines
    for ((i = 0; i < ${#keys[@]}; i++)); do
        k="${keys[i]}"
        c="${colors[i]}"
        l="${left["$k"]%$'\n'}"
        r="${right["$k"]%$'\n'}"
        [[ -z "${l//[$'\n']/}${r//[$'\n']/}" ]] && continue

        inner+=("")
        inner+=("$(_pill "$c" "${labels[i]}")")

        mapfile -t l_lines <<<"$l"
        mapfile -t r_lines <<<"$r"
        [[ ${#l_lines[@]} -eq 1 && -z ${l_lines[0]} && -z $l ]] && l_lines=()
        [[ ${#r_lines[@]} -eq 1 && -z ${r_lines[0]} && -z $r ]] && r_lines=()

        local max_n=$((${#l_lines[@]} > ${#r_lines[@]} ? ${#l_lines[@]} : ${#r_lines[@]}))
        local max_l=0 idx item_vis
        for ((idx = 0; idx < ${#l_lines[@]}; idx++)); do
            item_vis=$(_vis_len "${l_lines[idx]}")
            ((item_vis > max_l)) && max_l=$item_vis
        done

        for ((idx = 0; idx < max_n; idx++)); do
            l_item="${l_lines[idx]-}"
            r_item="${r_lines[idx]-}"
            l_vis=$(_vis_len "$l_item")
            l_pad=$((max_l - l_vis))
            ((l_pad < 0)) && l_pad=0

            printf -v row '  \033[1m%s%s\033[0m%*s   %s%s\033[0m' \
                "$(_fg "$c")" "$l_item" "$l_pad" "" "$(_fg "$c")" "$r_item"
            inner+=("$row")
        done
    done

    local border_fg top_bottom blank_line line_vis r_pad
    border_fg="$(_fg 14)"
    printf -v top_bottom '%.0s─' $(seq 1 $((w + 4)))
    printf -v blank_line '%*s' "$((w + 4))" ""

    printf '%s╭%s╮\033[0m\n' "$border_fg" "$top_bottom"
    printf '%s│\033[0m%s%s│\033[0m\n' "$border_fg" "$blank_line" "$border_fg"

    for line in "${inner[@]}"; do
        line_vis=$(_vis_len "$line")
        r_pad=$((w - line_vis))
        ((r_pad < 0)) && r_pad=0
        printf '%s│\033[0m  %s%*s  %s│\033[0m\n' "$border_fg" "$line" "$r_pad" "" "$border_fg"
    done

    printf '%s│\033[0m%s%s│\033[0m\n' "$border_fg" "$blank_line" "$border_fg"
    printf '%s╰%s╯\033[0m\n' "$border_fg" "$top_bottom"
}
