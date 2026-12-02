# Hints: backups

- Template from `kata learn e10`. Options with `getopts ':n:'`; check
  `[[ $keep =~ ^[0-9]+$ ]] && (( keep >= 1 ))` and `(( $# == 2 ))`.
- `src=${src%/}` (drop a trailing slash), `name=${src##*/}`,
  `stamp=${BACKUP_STAMP:-$(date +%Y%m%d-%H%M%S)}`.
- Archive with relative paths: `tar -czf "$archive" -C "$(dirname "$src")" --exclude='*.tmp' --exclude='cache' "$name"`.
  Check with `tar -tzf`.
- Lock: `mkdir "$dest/.backup.lock" 2>/dev/null || die "another backup is running"`.
  `mkdir` is atomic: only one process can create the directory. Set the
  trap **after** you got the lock, or you'd delete someone else's lock.
- Retention: `mapfile -t all < <(ls "$dest"/"$name"-*.tar.gz 2>/dev/null | sort)`,
  then delete `"${all[@]:0:${#all[@]}-keep}"` when there are more than KEEP.
