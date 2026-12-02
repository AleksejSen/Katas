# Learn: bash scripting for admins

A one-liner you run yourself can be sloppy: you see the output and fix
things by hand. A **script** runs at 03:00 from cron, gets called by other
scripts, and is used by colleagues who pass the wrong arguments. It must:

1. **fail loudly**: stop at the first error and say what went wrong
2. **talk properly**: results on stdout, errors on stderr, meaningful exit codes
3. **check its input** before it changes anything
4. **clean up** temporary files, however it ends
5. **not run twice** at the same time when that would be harmful
6. **log** where admins look: the journal

The language basics (`if`, test flags, loops, functions) are in e26,
arrays, `printf`, here-docs, expansions, fds and jobs in e27.
This guide is the admin toolbox around them.

---

## 1. The skeleton

```bash
#!/usr/bin/env bash
# name.sh [-v] -f FILE ARG...  - one line saying what it does
set -euo pipefail

usage() { echo "usage: name.sh [-v] -f FILE ARG..." >&2; exit 2; }
die()   { echo "error: $*" >&2; exit 1; }
log()   { echo "$(date '+%F %T') $*" >&2; }

main() {
    local verbose=0 file=""
    while getopts ':vf:h' opt; do
        case $opt in
            v) verbose=1 ;;
            f) file=$OPTARG ;;
            h) usage ;;
            *) usage ;;
        esac
    done
    shift $((OPTIND - 1))
    [[ -n $file && $# -gt 0 ]] || usage
    [[ -r $file ]] || die "cannot read $file"

    # ... the actual work ...
}

main "$@"
```

## 2. Strict mode: `set -euo pipefail`

| Option | Effect | Without it |
|---|---|---|
| `-e` | exit when a command fails | the script continues after errors: `cd /backup` fails, `rm -rf *` runs in the wrong place |
| `-u` | using an unset variable is an error | `rm -rf "$DIR/"` with a typo in DIR becomes `rm -rf /` |
| `-o pipefail` | a pipeline fails if **any** part fails | `cmd_that_fails \| tee log` counts as success |

`-e` has exceptions you need to know:

```bash
grep -q x file || true          # a command allowed to "fail": add || true
if grep -q x file; then ...     # commands in if/while/&&/|| conditions don't trigger -e
count=$(grep -c x file || true) # grep -c exits 1 when it finds 0 matches!
local out=$(cmd)                # `local` hides cmd's exit status: write `local out; out=$(cmd)`
(( n++ ))                       # exit status 1 when n was 0! Use n=$((n + 1))
```

Sometimes `-e` gets in the way, e.g. a script whose job is to *look at*
exit codes (like `svc-check.sh`). Then leave it out on purpose and handle
every status yourself.

`-u` and optional arguments: `${1:-default}`, `${VAR:-}`.

## 3. Exit codes, stdout and stderr

```bash
echo "result"                   # stdout: the data, for pipes and other scripts
echo "error: no such file" >&2  # stderr: messages for humans
exit 0                          # success
exit 1                          # failure
exit 2                          # usage error (convention: grep, diff, getopts tools)
```

Conventions to follow: 126 = not executable, 127 = command not found,
128+N = killed by signal N (130 = Ctrl+C/INT, 143 = TERM), 124 = `timeout`.

A status can carry information. `svc-check.sh` returns the number of
problems, `grep` 0/1/2 = found/not found/error, `diff` 0/1/2 =
same/different/trouble. Keep it below 126.

```bash
if ./svc-check.sh nginx postgresql; then echo "all fine"; else echo "$? problems"; fi
```

## 4. Options: `getopts`

```bash
while getopts ':t:vn' opt; do     # t takes a value (t:), v and n are flags
    case $opt in
        t) threshold=$OPTARG ;;
        v) verbose=1 ;;
        n) dry_run=1 ;;
        :) echo "option -$OPTARG needs a value" >&2; exit 2 ;;
        \?) echo "unknown option -$OPTARG" >&2; exit 2 ;;
    esac
done
shift $((OPTIND - 1))             # now "$@" holds the non-option arguments
```

The leading `:` in `':t:vn'` = silent mode: you print the errors.
`getopts` handles `-v -t 5`, `-vt5`, `-t 5 -v`, but **not** long
options (`--verbose`). For those, use a `while`/`case`/`shift` loop.

**Validate** everything before doing anything:

```bash
[[ $threshold =~ ^[0-9]+$ ]] || usage           # a number
[[ -d $dir ]] || die "no such directory: $dir"
[[ $(id -u) -eq 0 ]] || die "run as root"
command -v rsync >/dev/null || die "rsync is not installed"
```

## 5. Reading data: `mapfile`, `read`

```bash
mapfile -t lines < /etc/passwd          # one array element per line (-t strips the \n)
mapfile -t users < <(getent passwd | cut -d: -f1)
for line in "${lines[@]}"; do
    IFS=: read -r name _ uid _ _ home shell <<< "$line"   # split a line on ':'
done

while IFS=, read -r host port; do       # stream a file line by line (no array)
    echo "$host:$port"
done < hosts.csv

mapfile -d '' -t files < <(find /backup -name '*.tar.gz' -print0)   # NUL-separated: any file name works
```

`read -r` = don't interpret backslashes. `_` is a throw-away variable.
Never use `for f in $(ls)` or `for line in $(cat file)`: they break on
spaces and expand `*`.

## 6. Temporary files and cleanup: `mktemp` + `trap`

```bash
work=$(mktemp -d)                        # unique, private (700)
trap 'rm -rf "$work"' EXIT               # runs on exit, set -e, and in bash also on INT/TERM/HUP
```

In **bash**, the EXIT trap also runs when the script is stopped by Ctrl+C
(INT), `kill` (TERM) or a closed terminal (HUP). Nothing runs on
`kill -9` (KILL can't be caught), so leftovers are still possible:
clean up stale temp files at the start of the next run if it matters.
Plain `sh` (dash) does **not** run EXIT on signals. There you need
`trap 'exit 143' TERM` and `trap 'exit 130' INT` as well. Those are also
handy in bash when you want a message or a specific exit code. Test it:
start the script, `kill` it, and look in `/tmp`.

Other uses: `trap 'echo "failed at line $LINENO" >&2' ERR` for debugging,
or `trap '' HUP` to ignore a signal.

## 7. Only one at a time: `flock`

```bash
exec 9> /var/lock/deploy.lock            # open fd 9 on the lock file (kept open until the script ends)
flock -n 9 || die "another deploy is running"    # -n: don't wait
# flock -w 30 9 || die "timeout"         # or wait up to 30 s
```

The lock goes away **automatically** when the process ends (even with
`kill -9`), because the kernel closes the fd. A "PID file" check can't do
that, which is why stale PID files are a classic bug.

From cron, without changing the script:
`*/5 * * * * flock -n /var/lock/job.lock /usr/local/bin/job.sh`.

## 8. Safe changes: check first, switch atomically

Deploy and config scripts should never leave a half-done state:

```bash
tar -xzf "$tarball" -C "$work"                   # 1. prepare everything off to the side
[[ $(cat "$work/VERSION") == "$version" ]] || die "wrong version"   # 2. verify
mv "$work" "releases/$version"                   # 3. move into place
ln -sfn "releases/$version" current.new          # 4. switch with ONE rename():
mv -T current.new current                        #    readers see old or new, never nothing

cp nginx.conf.new /etc/nginx/nginx.conf.tmp && nginx -t -c /etc/nginx/nginx.conf.tmp \
    && mv /etc/nginx/nginx.conf.tmp /etc/nginx/nginx.conf      # same idea for config files
```

A **dry-run** option (`-n`) that prints what *would* happen is cheap to
add and makes scripts trustworthy.

## 9. Logging

```bash
logger -t backup "started"                       # → journal (and /var/log/syslog)
logger -t backup -p user.err "FAILED: disk full" # with priority
exec > >(logger -t backup) 2>&1                  # everything the script prints → journal
journalctl -t backup --since today               # read it back (e18)
```

In cron, output that isn't redirected is e-mailed (usually to nobody).
Send it to the journal: `... 2>&1 | logger -t job`.

## 10. cron and systemd specifics

Scripts run by cron or systemd get a **minimal environment**:

- `PATH=/usr/bin:/bin` (cron). Use full paths, or set `PATH=` at the top
  of the crontab or script.
- the working directory is `$HOME` (cron) or `/` (systemd). Use absolute
  paths, or `cd "$(dirname "$0")"`.
- no terminal: no prompts, no colours, `read` gets nothing.
- `%` is special in crontab lines: escape it as `\%` (`date +\%F`).

## 11. Lint: `shellcheck`

`shellcheck` finds the classic bugs before they run: unquoted variables,
`$?` used too late, `cd` without `|| exit`, `local x=$(cmd)` hiding
errors, globs on `ls` output, and more.

```bash
shellcheck script.sh               # all findings, each with a code like SC2086
shellcheck -S warning script.sh    # only warnings and errors
# shellcheck disable=SC2034        # silence one finding on the next line (say why!)
```

The most common ones:

| Code | Problem | Fix |
|---|---|---|
| SC2086 | `$var` unquoted: splits on spaces, expands `*` | `"$var"` |
| SC2164 | `cd dir` may fail, the script continues elsewhere | `cd dir \|\| exit` |
| SC2155 | `local x=$(cmd)` hides cmd's exit status | `local x; x=$(cmd)` |
| SC2045 | `for f in $(ls)` | `for f in ./*` |
| SC2002 | `cat file \| grep` | `grep ... file` (style) |
| SC2181 | `if [ $? -eq 0 ]` | `if cmd; then` |

## Cheat sheet

| Pattern | Code |
|---|---|
| strict mode | `set -euo pipefail` |
| usage error | `echo "usage: ..." >&2; exit 2` |
| fatal error | `die() { echo "error: $*" >&2; exit 1; }` |
| options | `while getopts ':ab:' o; do case $o in ...; esac; done; shift $((OPTIND-1))` |
| default value | `${1:-default}` |
| number check | `[[ $x =~ ^[0-9]+$ ]]` |
| file → array | `mapfile -t arr < file` |
| split a line | `IFS=: read -r a b c <<< "$line"` |
| any file names | `find ... -print0 \| ...`, `mapfile -d ''` |
| temp dir | `d=$(mktemp -d); trap 'rm -rf "$d"' EXIT` |
| cleanup in plain sh | `trap 'exit 143' TERM; trap 'exit 130' INT` |
| single instance | `exec 9>lock; flock -n 9 \|\| die busy` |
| atomic symlink | `ln -sfn target l.new && mv -T l.new l` |
| log | `logger -t tag -p user.err msg` |
| own directory | `cd "$(dirname "$0")"` |
| lint | `shellcheck -S warning *.sh` |
