# Solution: bash scripting for admins

Each script below is one possible answer. They're written so `shellcheck`
is happy and each one follows the same skeleton: strict mode, `usage`,
`die`, argument checks first, work second.

```bash
cd ~/practice/e28

# 1 ---------------------------------------------------------------
cat > disk-alert.sh <<'SH'
#!/usr/bin/env bash
# disk-alert.sh [-t PERCENT] MOUNT...  - warn when filesystems are too full
set -euo pipefail

usage() { echo "usage: disk-alert.sh [-t PERCENT] MOUNT..." >&2; exit 2; }

threshold=90
while getopts ':t:h' opt; do
    case $opt in
        t) threshold=$OPTARG ;;
        *) usage ;;
    esac
done
shift $((OPTIND - 1))
[[ $threshold =~ ^[0-9]+$ && $# -gt 0 ]] || usage

status=0
for mnt in "$@"; do
    if ! mountpoint -q "$mnt" 2>/dev/null && [[ ! -d $mnt ]]; then
        echo "ERROR $mnt not found" >&2
        exit 2
    fi
    pct=$(df --output=pcent "$mnt" | tail -n1 | tr -dc '0-9')
    if (( pct >= threshold )); then
        echo "ALERT $mnt $pct%"
        logger -t disk-alert -p user.warning "$mnt at $pct%"
        status=1
    else
        echo "OK $mnt $pct%"
    fi
done
exit "$status"
SH

# 2 ---------------------------------------------------------------
cat > users.sh <<'SH'
#!/usr/bin/env bash
# users.sh - login users (UID 1000-59999 with a real shell): NAME UID HOME
set -euo pipefail

mapfile -t lines < /etc/passwd
for line in "${lines[@]}"; do
    IFS=: read -r name _ uid _ _ home shell <<< "$line"
    (( uid >= 1000 && uid < 60000 )) || continue
    [[ $shell == */nologin || $shell == */false ]] && continue
    echo "$name $uid $home"
done | sort -k2,2n
SH

# 3 ---------------------------------------------------------------
cat > svc-check.sh <<'SH'
#!/usr/bin/env bash
# svc-check.sh UNIT...  - state of each unit; exit status = number of problems
set -uo pipefail          # no -e: non-zero exit codes from systemctl are expected here

problems=0
for unit in "$@"; do
    if [[ $(systemctl show -p LoadState --value "$unit" 2>/dev/null) == not-found ]]; then
        state=missing
    else
        state=$(systemctl is-active "$unit" 2>/dev/null)
    fi
    echo "$unit $state"
    [[ $state == active ]] || problems=$((problems + 1))
done
exit "$problems"
SH

# 4 ---------------------------------------------------------------
cat > deploy.sh <<'SH'
#!/usr/bin/env bash
# deploy.sh -v VERSION  - unpack dist/app-VERSION.tar.gz into releases/VERSION
#                         and switch the 'current' symlink to it, atomically
set -euo pipefail

usage() { echo "usage: deploy.sh -v VERSION" >&2; exit 2; }
die()   { echo "error: $*" >&2; exit 1; }

cd "$(dirname "$0")"
version=""
while getopts ':v:h' opt; do
    case $opt in
        v) version=$OPTARG ;;
        *) usage ;;
    esac
done
[[ -n $version ]] || usage
tarball=dist/app-$version.tar.gz
[[ -f $tarball ]] || die "no such release $version"

# only one deploy at a time: fd 9 holds the lock until the script ends
exec 9> .deploy.lock
flock -n 9 || die "another deploy is running"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT    # bash runs it on INT/TERM/HUP too (not on kill -9)

tar -xzf "$tarball" -C "$work"
sleep "${DEPLOY_PAUSE:-0}"    # test hook: makes the deploy slow
inside=$(cat "$work/VERSION")
[[ $inside == "$version" ]] || die "tarball contains version $inside, expected $version"

rm -rf "releases/$version"
mv "$work" "releases/$version"
ln -sfn "releases/$version" current.new && mv -T current.new current   # atomic switch
echo "deployed $version"
SH

# 5 ---------------------------------------------------------------
cat > prune.sh <<'SH'
#!/usr/bin/env bash
# prune.sh -d DIR -k KEEP [-n]  - keep the KEEP newest *.tar.gz in DIR
set -euo pipefail

usage() { echo "usage: prune.sh -d DIR -k KEEP [-n]" >&2; exit 2; }

dir="" keep="" dry=0
while getopts ':d:k:n' opt; do
    case $opt in
        d) dir=$OPTARG ;;
        k) keep=$OPTARG ;;
        n) dry=1 ;;
        *) usage ;;
    esac
done
[[ -d $dir && $keep =~ ^[0-9]+$ ]] || usage

# newest first, NUL-separated so any file name works
mapfile -d '' -t files < <(find "$dir" -maxdepth 1 -type f -name '*.tar.gz' -printf '%T@ %p\0' \
                           | sort -z -rn | cut -z -d' ' -f2-)
old=("${files[@]:keep}")
for (( i = ${#old[@]} - 1; i >= 0; i-- )); do          # oldest first
    f=${old[i]}
    if (( dry )); then
        echo "would delete ${f##*/}"
    else
        rm -- "$f" && echo "deleted ${f##*/}"
    fi
done
SH

chmod 755 ./*.sh
./disk-alert.sh -t 0 / ; ./users.sh ; ./svc-check.sh cron ssh.socket

# 5b --------------------------------------------------------------
cat > setconf.sh <<'SH'
#!/usr/bin/env bash
# setconf.sh FILE KEY VALUE - set KEY=VALUE in FILE, atomically
set -euo pipefail
(( $# == 3 )) || { echo "usage: setconf.sh FILE KEY VALUE" >&2; exit 2; }
file=$1 key=$2 value=$3
[[ -f $file ]] || { echo "error: no such file: $file" >&2; exit 1; }
# same directory: mv is then a rename() on one filesystem, i.e. atomic
tmp=$(mktemp "$(dirname -- "$file")/.setconf.XXXXXX")
trap 'rm -f -- "$tmp"' EXIT
awk -v k="$key" -v v="$value" '
    index($0, k "=") == 1 { print k "=" v; done = 1; next }
    { print }
    END { if (!done) print k "=" v }' "$file" > "$tmp"
chmod --reference="$file" "$tmp"
mv -f -- "$tmp" "$file"
SH

( crontab -l 2>/dev/null; echo '*/10 * * * * /home/student/practice/e28/disk-alert.sh -t 85 / 2>&1 | logger -t disk-alert-cron' ) | crontab -
crontab -l

# 7 ---------------------------------------------------------------
shellcheck ./*.sh && echo "shellcheck: clean"
```

Why does one `EXIT` trap cover `kill` too? Bash runs the EXIT trap when the
script ends normally, through `set -e`, or through INT/TERM/HUP. Only
`kill -9` skips it. In plain `sh` you would add `trap 'exit 143' TERM` and
`trap 'exit 130' INT`.

Why `ln -sfn ... current.new && mv -T current.new current`? `ln -sfn`
on an existing link is *remove + create*, so for a moment there is no
`current`. `mv -T` is a single `rename()`, so the app always sees either
the old release or the new one.
