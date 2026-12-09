show_info() {
    [[ $# -ge 1 ]] || {
        show_error "${FUNCNAME[0]} requires text."
        return 1
    }
    local text="$1"

    printf '\e[1;48;5;%s;38;5;%sm ℹ INFO \e[0m\e[38;5;%sm %s \e[0m\n' \
        "$COLOR_INFO" "$COLOR_CONTRAST" \
        "$COLOR_INFO" "$text"
}
