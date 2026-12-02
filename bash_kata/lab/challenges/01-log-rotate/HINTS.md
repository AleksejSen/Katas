# Hints: log rotation

- Start from the script template in `kata learn e10`: `set -euo pipefail`,
  `usage`, `die`, `main "$@"`.
- Options: `getopts ':k:' opt`, then `shift $((OPTIND - 1))`; validate with
  `[[ $keep =~ ^[0-9]+$ ]] && (( keep >= 2 ))`.
- Loop: `shopt -s nullglob; for f in "$dir"/*.log; do ...` (nullglob: no
  logs = no loop). `name=${f##*/}`.
- Empty: `[[ -s $f ]] || { echo "skipped $name"; continue; }`
- Shift from the top down, or you overwrite files:
  `rm -f "$f.$keep.gz"; for ((n = keep - 1; n >= 2; n--)); do [[ -e $f.$n.gz ]] && mv "$f.$n.gz" "$f.$((n + 1)).gz"; done`
- `gzip -c "$f.1" > "$f.2.gz" && rm "$f.1"` or `gzip "$f.1" && mv "$f.1.gz" "$f.2.gz"`.
- Same permissions: `mode=$(stat -c %a "$f")`, then after the move
  `: > "$f"; chmod "$mode" "$f"`. Or `install -m "$mode" /dev/null "$f"`.
- With `set -e`, `[[ -e x ]] && mv ...` as the last command in a loop can
  end the script when the test is false. Use `if`.
