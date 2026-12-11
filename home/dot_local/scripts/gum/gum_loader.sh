#!/usr/bin/env bash
set -euo pipefail

source "$HOME/dotfiles/home/dot_local/lib/paths.sh"

# source all gum helper functions
for _gum_file in "$_gum_lib_dir"/*; do
    [[ -f $_gum_file ]] || continue
    source "$_gum_file"
done
unset _gum_lib_dir _gum_file

require_binaries gum
