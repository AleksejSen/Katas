# Solution: log rotation

```bash
#!/usr/bin/env bash
# rotate.sh - rotate *.log files in a directory
set -euo pipefail

usage() { echo "usage: ${0##*/} [-k KEEP] DIR   (KEEP >= 2, default 3)"; }
die()   { echo "error: $*" >&2; exit 1; }

rotate_one() {
    local f=$1 keep=$2 name=${1##*/} mode n
    if [[ ! -s $f ]]; then
        echo "skipped $name"
        return
    fi
    rm -f "$f.$keep.gz"
    for (( n = keep - 1; n >= 2; n-- )); do
        if [[ -e $f.$n.gz ]]; then mv "$f.$n.gz" "$f.$((n + 1)).gz"; fi
    done
    if [[ -e $f.1 ]]; then gzip -c "$f.1" > "$f.2.gz" && rm "$f.1"; fi
    mode=$(stat -c %a "$f")
    mv "$f" "$f.1"
    : > "$f"
    chmod "$mode" "$f"
    echo "rotated $name"
}

main() {
    local keep=3 opt dir f
    while getopts ':k:' opt; do
        case $opt in
            k) keep=$OPTARG ;;
            *) usage >&2; exit 2 ;;
        esac
    done
    shift $((OPTIND - 1))
    if ! [[ $keep =~ ^[0-9]+$ ]] || (( keep < 2 )) || (( $# != 1 )); then
        usage >&2
        exit 2
    fi
    dir=$1
    [[ -d $dir ]] || die "$dir is not a directory"

    shopt -s nullglob
    for f in "$dir"/*.log; do
        rotate_one "$f" "$keep"
    done
}

main "$@"
```

Save it as `~/practice/01/rotate.sh` and try it on the practice logs:
`bash rotate.sh logs; ls logs`.

## Why

- Renaming from the **highest number down** is the heart of rotation:
  going up would move `.2` onto `.3` before `.3` was moved away.
- `nullglob` makes `"$dir"/*.log` expand to nothing when there are no
  logs; without it, the loop would run once with the literal pattern.
- Re-creating the file with the old mode matters for real services: a log
  that suddenly is world-readable, or not writable by the app, is a bug.
  (Real logrotate also keeps the owner, and has a `copytruncate` mode for
  programs that keep the file open.)
- `if ...; then ...; fi` instead of `[[ ]] && ...` keeps `set -e` from
  stopping the script when the test is false.
