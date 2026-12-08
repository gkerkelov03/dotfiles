gum_confirm_action() {
    local question="${1:?Missing question for confirm}"
    gum confirm "$question" \
        --prompt.foreground="$COLOR_STEP" \
        --selected.background="$COLOR_STEP" \
        --selected.foreground="$COLOR_CONTRAST" \
        --unselected.background="$COLOR_MUTED" \
        --unselected.foreground="$COLOR_CONTRAST"
}
