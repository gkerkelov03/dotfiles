show_step() {
    local text="${1:?Missing text for show-step}"
    printf '\e[1;38;5;%sm┃\e[0m\e[1;38;5;%sm ▶ %s \e[0m\n' "$COLOR_STEP" "$COLOR_STEP" "$text"
}
