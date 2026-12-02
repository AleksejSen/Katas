# Solution: backups

```bash
#!/usr/bin/env bash
# backup.sh - timestamped tar.gz backups with retention and a lock
set -euo pipefail

usage() { echo "usage: ${0##*/} [-n KEEP] SRC DEST"; }
die()   { echo "error: $*" >&2; exit 1; }

main() {
    local keep=5 opt
    while getopts ':n:' opt; do
        case $opt in
            n) keep=$OPTARG ;;
            *) usage >&2; exit 2 ;;
        esac
    done
    shift $((OPTIND - 1))
    if (( $# != 2 )) || ! [[ $keep =~ ^[0-9]+$ ]] || (( keep < 1 )); then
        usage >&2
        exit 2
    fi

    local src=${1%/} dest=${2%/}
    [[ -d $src ]] || die "$src is not a directory"
    mkdir -p "$dest"

    lock=$dest/.backup.lock
    mkdir "$lock" 2>/dev/null || die "another backup is running"
    trap 'rmdir "$lock"' EXIT

    local name=${src##*/}
    local stamp=${BACKUP_STAMP:-$(date +%Y%m%d-%H%M%S)}
    local archive=$dest/$name-$stamp.tar.gz
    tar -czf "$archive" -C "$(dirname "$src")" \
        --exclude='*.tmp' --exclude='cache' "$name"
    echo "$archive"

    local all removed=0
    mapfile -t all < <(ls "$dest/$name"-*.tar.gz | sort)
    if (( ${#all[@]} > keep )); then
        removed=$(( ${#all[@]} - keep ))
        rm -f -- "${all[@]:0:removed}"
    fi
    echo "kept $(( ${#all[@]} - removed )), removed $removed"
}

main "$@"
```

## Why

- `tar -C DIR NAME` changes into DIR first, so paths in the archive start
  with `NAME/`. Without it, tar stores `home/student/...` (minus the
  leading `/`), and restoring gets messy.
- `--exclude='cache'` matches any path **component** called `cache`, so
  both `site/cache` and `site/uploads/cache` are left out.
- `mkdir` as a lock is **atomic**: if two runs start at once, exactly one
  `mkdir` succeeds. Testing `[[ -e lock ]]` and then creating it has a gap
  in which both runs could pass the test. (`flock` is the other standard
  answer: `exec 9> "$lock"; flock -n 9 || die ...`.)
- The trap is set **after** taking the lock: a run that finds the lock busy
  must not remove it on its way out.
- `lock` is deliberately not `local`: the EXIT trap runs after `main` has
  returned, when its local variables are gone.
- Retention by name works because the stamp sorts the same way as time.
  `ls -t` (by mtime) would break when files are copied or restored.
