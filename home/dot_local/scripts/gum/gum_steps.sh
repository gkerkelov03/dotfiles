#!/usr/bin/env bash
set -euo pipefail

gum_current_step=0
gum_total_steps=0

print_usage() {
    gum_show_usage "steps" "Track and print numbered progress steps" \
        "@usage:gum_set_total_steps <count>|Set how many steps the script has" \
        "@usage:gum_finish_step <text>|Advance the counter and print a step line" \
        "@usage:gum_current_step_failed|Advance the counter without printing" \
        "@flag:-h, --help|Show this help output (works on every function)" \
        "@example:gum_set_total_steps 3|Announce a three-step script" \
        "@example:gum_finish_step \"Install packages\"|Print \"Step 1/3: Install packages\"" \
        "@example:gum_current_step_failed|Keep numbering in sync after a failed step" \
        "@env:COLOR_STEP|Color of the step line" \
        "@note:The count must be a non-negative integer." \
        "@note:Call gum_set_total_steps once before the first gum_finish_step." \
        "@note:The counter is a shell variable, so don't call these inside a subshell."
}

gum_set_total_steps() {
    if [[ ${1-} == -h || ${1-} == --help ]]; then
        print_usage
        return 0
    fi

    [[ $# -ge 1 ]] || {
        show_error "${FUNCNAME[0]} requires total steps count."
        return 1
    }

    [[ $1 =~ ^[0-9]+$ ]] || {
        show_error "${FUNCNAME[0]}: total steps must be a non-negative integer, got '$1'."
        return 1
    }

    gum_total_steps="$1"
}

gum_finish_step() {
    if [[ ${1-} == -h || ${1-} == --help ]]; then
        print_usage
        return 0
    fi

    [[ $# -ge 1 ]] || {
        show_error "${FUNCNAME[0]} requires text."
        return 1
    }

    local text="$1"

    gum_current_step=$((gum_current_step + 1))

    printf '\e[1;38;5;%sm┃\e[0m\e[1;38;5;%sm ▶ Step %s/%s: %s \e[0m\n' \
        "$COLOR_STEP" "$COLOR_STEP" \
        "$gum_current_step" "$gum_total_steps" "$text"
}

gum_current_step_failed() {
    if [[ ${1-} == -h || ${1-} == --help ]]; then
        print_usage
        return 0
    fi

    gum_current_step=$((gum_current_step + 1))
}
