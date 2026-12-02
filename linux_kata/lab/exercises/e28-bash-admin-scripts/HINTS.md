# Hints: bash scripting for admins

**Skeleton for every script**

```bash
#!/usr/bin/env bash
set -euo pipefail
usage() { echo "usage: name.sh ..." >&2; exit 2; }
die()   { echo "error: $*" >&2; exit 1; }
while getopts ':t:h' opt; do
    case $opt in
        t) threshold=$OPTARG ;;
        *) usage ;;
    esac
done
shift $((OPTIND - 1))
```

1. Usage percentage of one mount: `df --output=pcent "$mnt" | tail -n1 |
   tr -dc '0-9'`. Compare numbers with `(( pct >= threshold ))`. Check a
   value is a number with `[[ $x =~ ^[0-9]+$ ]]`. Journal: `logger -t TAG
   MESSAGE`. Remember the final status in a variable and `exit "$status"`
   at the end.
2. `mapfile -t lines < /etc/passwd`, then
   `IFS=: read -r name _ uid _ _ home shell <<< "$line"`. Pipe the loop into
   `sort -k2,2n`.
3. For a missing unit, `systemctl is-active` says `inactive`, not "missing".
   `systemctl show -p LoadState --value UNIT` says `not-found`. With `set -e`,
   `systemctl is-active` on an inactive unit (exit 3) would end the script:
   leave out `-e` here, or add `|| true`.
4. In order: getopts → does the tarball exist → `exec 9> .deploy.lock;
   flock -n 9 || die ...` → `work=$(mktemp -d)` and
   `trap 'rm -rf "$work"' EXIT` → `tar -xzf ... -C "$work"` → compare
   `VERSION` → `mv` → `ln -sfn`. In bash the EXIT trap also runs when the
   script is killed with TERM or INT. `cd "$(dirname "$0")"` makes relative
   paths work from anywhere.
5. List with mtimes: `find "$dir" -maxdepth 1 -type f -name '*.tar.gz'
   -printf '%T@ %p\0'`, sort newest first with `sort -z -rn`, cut the time
   off with `cut -z -d' ' -f2-`, read into an array with `mapfile -d '' -t`.
   Everything after the first KEEP entries goes: `"${files[@]:keep}"`.
6. `crontab -e`, or `(crontab -l; echo '...') | crontab -`. Use full paths:
   cron's `PATH` and working directory are minimal.
7. `shellcheck script.sh` explains each finding with a code like SC2086.
   Look it up: `https://www.shellcheck.net/wiki/SC2086`.

**5b setconf.sh:** `tmp=$(mktemp "$(dirname "$file")/.setconf.XXXXXX")` and
`trap 'rm -f "$tmp"' EXIT` (after a successful `mv` there is nothing left
to remove). Build the new content with awk: `index($0, k "=") == 1` matches
lines that *start* with `KEY=`, so `# port=1` is left alone. Copy the mode
with `chmod --reference="$file" "$tmp"` (mktemp creates 600), then
`mv -f "$tmp" "$file"`.
