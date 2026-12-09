confirm() {
    [[ $# -ge 1 ]] || {
        show_error "${FUNCNAME[0]} requires a question."
        return 1
    }
    local question="$1"

    gum confirm "$question" \
        --prompt.foreground="$COLOR_STEP" \
        --selected.background="$COLOR_STEP" \
        --selected.foreground="$COLOR_CONTRAST" \
        --unselected.background="$COLOR_MUTED" \
        --unselected.foreground="$COLOR_CONTRAST"
}
