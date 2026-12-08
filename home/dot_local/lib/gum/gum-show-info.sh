gum_show_info() {
    local text="${1:?Missing text for show-info}"
    local badge body
    badge=$(CLICOLOR_FORCE=1 gum style \
        --background "$COLOR_INFO" \
        --foreground "$COLOR_CONTRAST" \
        --bold \
        --padding "0 1" \
        "ℹ INFO")

    body=$(CLICOLOR_FORCE=1 gum style \
        --foreground "$COLOR_INFO" \
        --padding "0 1" \
        "$text")

    gum join --horizontal --align center "$badge" "$body"
}
