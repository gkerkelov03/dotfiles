#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 3 ]]; then
    cat >&2 <<'EOF'
Usage: cut-video <FILE> <FROM> <TO>

  FROM: a time, or 'start' (or '-' or '0') for the beginning
  TO:   a time, or 'end' (or '-') for the end of the file

Examples:
  cut-video test.mp4 5 10                # seconds
  cut-video test.mp4 1:30 2:30           # minutes:seconds
  cut-video test.mp4 00:01:30 00:02:30   # hours:minutes:seconds
  cut-video test.mp4 1:30 150            # mixed also works
  cut-video test.mp4 1:30 end            # from 1:30 to the end
  cut-video test.mp4 1:30 -              # same, using -
  cut-video test.mp4 start 1:30          # from the beginning to 1:30
  cut-video test.mp4 - 1:30              # same, using -
  cut-video test.mp4 0 1:30              # same, using 0
EOF
    exit 1
fi

file=$1
from=$2
to=$3

if [[ ! -f $file ]]; then
    echo "file not found: $file" >&2
    exit 1
fi

# FROM: "start", "-" or "0" = beginning. TO: "end" or "-" = end of file
ss_args=()
to_args=()
case $from in
    start|-|0) ;;
    *) ss_args=(-ss "$from") ;;
esac
case $to in
    end|-) ;;
    *) to_args=(-to "$to") ;;
esac

dir=$(dirname -- "$file")
base=$(basename -- "$file")

# split extension (a leading dot, as in ".hidden", is not an extension)
ext=""
name=$base
if [[ $base == ?*.* ]]; then
    ext=".${base##*.}"
    name=${base%.*}
fi

# Find a free name: name-cut.ext, name-cut2.ext, name-cut3.ext, ...
out="$dir/$name-cut$ext"
n=2
while [[ -e $out ]]; do
    out="$dir/$name-cut$n$ext"
    n=$((n + 1))
done

ffmpeg -hide_banner -loglevel error -nostats "${ss_args[@]}" "${to_args[@]}" -i "$file" -c copy -avoid_negative_ts make_zero "$out"
echo "Saved: $out"
