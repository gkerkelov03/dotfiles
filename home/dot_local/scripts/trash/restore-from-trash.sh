#!/usr/bin/env bash
set -euo pipefail

# -r or --root to see root's trash

root=false
for arg in "$@"; do
    case $arg in
        -r|--root) root=true ;;
        *)
            echo "usage: restore-from-trash [-r|--root]" >&2
            exit 1
            ;;
    esac
done

su=(env) # "env" normally (a harmless no-op prefix), "sudo" in root mode
channel=trash

if $root; then
    sudo -v # ask for the password once, up front
    su=(sudo)
    channel=trash-root
fi

# run tv through a pipe instead of $(...) so the preview renders, then read the picks back from a temp file
tmp=$(mktemp)
tv --ui-scale 100 "$channel" | cat >"$tmp" || true
mapfile -t picks <"$tmp"
rm -f "$tmp"
[[ ${#picks[@]} -gt 0 ]] || exit 1

for pick in "${picks[@]}"; do
    # "<date> <time> <original path>"
    day=${pick%% *}
    rest=${pick#* }
    time=${rest%% *}
    orig=${rest#* }
    when="$day $time"

    idx=""
    while IFS= read -r row; do
        read -r r_idx r_day r_time r_path <<<"$row" || true
        if [[ -n ${r_path:-} && "$r_day $r_time" == "$when" && $r_path == "$orig" ]]; then
            idx=$r_idx
            break
        fi
    done < <("${su[@]}" trash-restore -- "$orig" </dev/null 2>/dev/null || true)

    if [[ -n $idx ]]; then
        echo "$idx" | "${su[@]}" trash-restore -- "$orig" >/dev/null 2>&1 || true
        if "${su[@]}" test -e "$orig"; then
            echo "restored  $orig"
        else
            echo "restore-from-trash: failed to restore $orig" >&2
        fi
    else
        echo "restore-from-trash: couldn't find '$orig' ($when) in trash" >&2
    fi
done
