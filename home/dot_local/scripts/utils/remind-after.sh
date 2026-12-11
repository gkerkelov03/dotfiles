#!/usr/bin/env bash
set -euo pipefail

usage=(
    "usage: reminder-after <time> <message>"
    "  time must include a unit:"
    "    30s       30 seconds"
    "    5m        5 minutes"
    "    2h        2 hours"
    "    1d        1 day"
    "    1h20m     combined: 1 hour 20 minutes"
    "    2d4h      combined: 2 days 4 hours"
    "    2d4h10m   combined: 2 days 4 hours 10 minutes"
)

if [[ $# -lt 2 ]]; then
    printf '%s\n' "${usage[@]}"
    exit 1
fi

when=$1
shift
msg="$*"

# reject plain numbers, a unit is mandatory
if [[ $when =~ ^[0-9]+$ ]]; then
    echo "missing unit: $when" >&2
    printf '%s\n' "${usage[@]}"
    exit 1
fi

# validate the time span before scheduling
if ! systemd-analyze timespan "$when" >/dev/null 2>&1; then
    echo "invalid time: $when" >&2
    printf '%s\n' "${usage[@]}"
    exit 1
fi

systemd-run --user --quiet --timer-property=AccuracySec=1s --on-active="$when" \
    notify-send -a Reminder -i alarm-clock "$msg"
echo "reminder set for $when from now: $msg"
