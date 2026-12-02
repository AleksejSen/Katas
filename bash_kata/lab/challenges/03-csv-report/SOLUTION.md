# Solution: CSV report

```bash
#!/usr/bin/env bash
# report.sh - sales summary per region from CSV exports
set -uo pipefail

usage() { echo "usage: ${0##*/} [-r REGION] FILE...   (- = stdin)"; }
die()   { echo "error: $*" >&2; exit 1; }

main() {
    local region='' opt f
    while getopts ':r:' opt; do
        case $opt in
            r) region=$OPTARG ;;
            *) usage >&2; exit 2 ;;
        esac
    done
    shift $((OPTIND - 1))
    (( $# > 0 )) || { usage >&2; exit 2; }

    local files=()
    for f in "$@"; do
        if [[ $f == - ]]; then
            files+=(/dev/stdin)
        else
            [[ -f $f ]] || die "$f not found"
            files+=("$f")
        fi
    done

    local tmp status
    tmp=$(mktemp)
    trap 'rm -f "$tmp"' EXIT

    awk -F, -v want="$region" -v out="$tmp" '
        { sub(/\r$/, "") }
        /^date,/ || /^$/ { next }
        NF != 4 || $4 !~ /^[0-9]+(\.[0-9]{1,2})?$/ {
            print "bad row " FILENAME ":" FNR > "/dev/stderr"
            bad = 1
            next
        }
        want != "" && $2 != want { next }
        { n[$2]++; s[$2] += $4; cnt++; sum += $4 }
        END {
            for (r in n) printf "%-8s %5d %10.2f\n", r, n[r], s[r] > out
            printf "%-8s %5d %10.2f\n", "TOTAL", cnt, sum > out
            exit bad ? 3 : 0
        }
    ' "${files[@]}"
    status=$?

    grep -v '^TOTAL ' "$tmp" | sort -k3,3nr
    grep '^TOTAL ' "$tmp"
    return "$status"
}

main "$@"
```

## Why

- `FNR` restarts at 1 for every file, `NR` counts across all files: use
  `FNR` for "line N of this file".
- `sub(/\r$/, "")` first, before any test: with Windows line endings the
  last field would be `500\r`, which fails the number check.
- The numeric regex is anchored (`^...$`), so `1,000` (which also has the
  wrong field count) and `12abc` are both rejected.
- `for (r in n)` has no order, so the region lines are sorted afterwards
  with `sort -k3,3nr` (total, numeric, descending), and the TOTAL line is
  kept out of the sort.
- No `set -e` here on purpose: awk's exit status 3 is a normal result, not
  an error that should stop the script before the report is printed.
