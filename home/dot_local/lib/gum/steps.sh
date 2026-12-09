gum_step_current=0
gum_step_total=0

# usage: init_steps <total>
init_steps() {
    [[ $# -ge 1 ]] || {
        show_error "${FUNCNAME[0]} requires a total step count."
        return 1
    }
    [[ $1 =~ ^[0-9]+$ ]] || {
        show_error "${FUNCNAME[0]}: total must be a non-negative integer, got '$1'."
        return 1
    }
    gum_step_total="$1"
    gum_step_current=0
}

# usage: show_finished_step <text>  (counts the step and prints it as done)
show_finished_step() {
    [[ $# -ge 1 ]] || {
        show_error "${FUNCNAME[0]} requires text."
        return 1
    }
    local text="$1"

    gum_step_current=$((gum_step_current + 1))

    printf '\e[1;38;5;%sm┃\e[0m\e[1;38;5;%sm ▶ Step %s/%s: %s \e[0m\n' \
        "$COLOR_STEP" "$COLOR_STEP" \
        "$gum_step_current" "$gum_step_total" "$text"
}

# usage: skip_step  (counts a step without printing it, e.g. after a failure)
skip_step() {
    gum_step_current=$((gum_step_current + 1))
}
