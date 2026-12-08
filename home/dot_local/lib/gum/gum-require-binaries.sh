gum_require_binaries() {
    if [[ $# -eq 0 ]]; then
        echo "Error: require-binaries needs at least one binary name." >&2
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
            echo "Error: '$item' is not reachable in PATH." >&2
        done
        return 1
    fi
}
