gum_spin_task() {
    local title="${1:?Missing title for spin}"
    shift
    [[ $# -eq 0 ]] && {
        echo "Error: spin requires a command." >&2
        return 1
    }

    gum spin \
        --spinner points \
        --spinner.foreground="$COLOR_STEP" \
        --title.foreground="$COLOR_INFO" \
        --title " $title" \
        -- "$@"
}
