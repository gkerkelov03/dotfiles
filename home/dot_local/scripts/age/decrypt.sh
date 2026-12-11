#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
    echo "usage: age-decrypt <input file> <output file>" >&2
    exit 1
fi

if [[ -e $2 ]]; then
    echo "age-decrypt: '$2' already exists" >&2
    exit 1
fi

if ! age -d -i ~/other/age-key.txt "$1" | age -d -o "$2"; then
    rm -f "$2"
    exit 1
fi
