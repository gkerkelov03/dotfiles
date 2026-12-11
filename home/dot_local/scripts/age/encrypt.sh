#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
    echo "usage: age-encrypt <input file> <output file>" >&2
    exit 1
fi

if [[ -e $2 ]]; then
    echo "age-encrypt: '$2' already exists" >&2
    exit 1
fi

recipient=$(age-keygen -y ~/other/age-key.txt)

# inner layer: passphrase, outer layer: post-quantum key
if ! age -p "$1" | age -r "$recipient" -o "$2"; then
    rm -f "$2"
    exit 1
fi
