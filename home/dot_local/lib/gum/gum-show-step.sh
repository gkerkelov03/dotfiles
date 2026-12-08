gum_show_step() {
    local text="${1:?Missing text for show-step}"
    echo ""
    local bar title
    bar=$(CLICOLOR_FORCE=1 gum style --foreground "$COLOR_STEP" --bold "┃")
    title=$(CLICOLOR_FORCE=1 gum style --foreground "$COLOR_STEP" --bold --padding "0 1" "▶ $text")

    gum join --horizontal --align center "$bar" "$title"
}
