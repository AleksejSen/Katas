#!/usr/bin/env bash
# Print the LEARN.md files of one kata collection, in reading order.
# Usage: tools/book/sources.sh <kata-dir>
#
# Order: the collection's own guide (<kata-dir>/LEARN.md) first, then the
# per-kata files. Lab collections put exercises before challenges. Git
# katas follow Overview.md, with any katas it does not list at the end.
set -euo pipefail

dir=${1:?usage: $0 <kata-dir>}
dir=${dir%/}

[[ -f $dir/LEARN.md ]] && echo "$dir/LEARN.md"

if [[ -f $dir/Overview.md ]]; then
    listed=$(grep -oP '\]\(\K[^/)]+(?=/+README\.md\))' "$dir/Overview.md" | awk '!seen[$0]++')
    for k in $listed; do
        [[ -f $dir/$k/LEARN.md ]] && echo "$dir/$k/LEARN.md"
    done
    find "$dir" -mindepth 2 -maxdepth 2 -name LEARN.md | sort -V | while read -r f; do
        k=$(basename "$(dirname "$f")")
        grep -qx "$k" <<<"$listed" || echo "$f"
    done
elif [[ -d $dir/lab ]]; then
    for sub in exercises challenges; do
        find "$dir/lab/$sub" -mindepth 2 -maxdepth 2 -name LEARN.md 2>/dev/null | sort -V
    done
else
    find "$dir" -mindepth 2 -maxdepth 2 -name LEARN.md | sort -V
fi
