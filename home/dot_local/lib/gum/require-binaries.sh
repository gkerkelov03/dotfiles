require_binaries() {
    if [[ $# -eq 0 ]]; then
        show_error "require-binaries needs at least one binary name."
        return 1
    fi

    local missing=()
    local bin

    for bin in "$@"; do
        if ! command -v "$bin" &>/dev/null; then
            missing+=("$bin")
        fi
    done

    if [[ ${#missing[@]} -gt 0 ]]; then
        local item

        for item in "${missing[@]}"; do
            show_error "'$item' is not reachable in PATH."
        done

        return 1
    fi
}
