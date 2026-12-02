# Learn: writing scripts like real tools

The earlier exercises taught the parts. This one is about putting them
together so a script is safe to hand to someone else or to cron: it stops
on errors, takes options, checks its input, cleans up, and is easy to
debug.

---

## 1. Strict mode

```bash
#!/usr/bin/env bash
set -euo pipefail
```

| Option | Effect |
|--------|--------|
| `-e` (errexit) | exit as soon as a command fails |
| `-u` (nounset) | using an unset variable is an error |
| `-o pipefail` | a pipeline fails if **any** part fails, not just the last |

What `-e` does **not** catch: commands in an `if`/`while` condition, the
left side of `&&` / `||`, commands negated with `!`. That is on purpose:
those are places where you test for failure.

Living with `-u`:

```bash
name=${1:-}               # optional argument: empty instead of an error
: "${EDITOR:=vi}"         # default for an environment variable
if [[ -n ${DEBUG:-} ]]; then set -x; fi
```

Living with `-e`:

```bash
grep -q pattern file || true          # a "failure" that is fine
count=$(grep -c x file || true)       # grep -c exits 1 when it counts 0
if ! cmd; then echo "cmd failed"; fi  # handle it yourself
```

## 2. Option parsing with getopts

`getopts` handles short options, bundling (`-vn3`) and values:

```bash
usage() { echo "usage: ${0##*/} [-v] [-n NUM] WORD..."; }

verbose=0 count=1
while getopts ':vn:h' opt; do      # n: = -n takes a value
    case $opt in
        v) verbose=1 ;;
        n) count=$OPTARG ;;
        h) usage; exit 0 ;;
        :) echo "-$OPTARG needs a value" >&2; exit 2 ;;
        ?) echo "unknown option -$OPTARG" >&2; usage >&2; exit 2 ;;
    esac
done
shift $((OPTIND - 1))              # now "$@" holds only the words
```

The leading `:` in the option string turns on **silent mode**: getopts
prints nothing itself, sets `opt` to `?` (unknown) or `:` (missing value)
and puts the option letter in `OPTARG`.

## 3. Long options by hand

`getopts` has no long options. The usual loop:

```bash
file='' verbose=0
while (( $# )); do
    case $1 in
        -f|--file)
            [[ $# -ge 2 ]] || { echo "error: $1 needs a value" >&2; exit 2; }
            file=$2; shift 2 ;;
        --file=*) file=${1#*=}; shift ;;
        -v|--verbose) verbose=1; shift ;;
        -h|--help) usage; exit 0 ;;
        --) shift; break ;;            # end of options
        -*) echo "unknown option $1" >&2; exit 2 ;;
        *) break ;;                    # first non-option
    esac
done
# "$@" is now the rest
```

`--` is a convention every tool follows: after it, `-x` is a normal
argument (`rm -- -file`).

## 4. Validating input

```bash
[[ $port =~ ^[0-9]+$ ]] && (( port >= 1 && port <= 65535 )) || die "bad port"

case $env in
    dev|staging|prod) ;;
    *) die "env must be dev, staging or prod" ;;
esac

re_email='^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'
[[ $email =~ $re_email ]] || die "bad email"
[[ -r $file ]] || die "cannot read $file"
```

### Numbers with leading zeros

In arithmetic a leading `0` means **octal**: `$(( 010 ))` is 8, and
`$(( 08 ))` is an error. Dates and months have leading zeros, so force base
10:

```bash
m=08
echo $(( 10#$m ))        # 8
```

## 5. Number bases

```bash
echo $(( 2#1010 ))       # 10    binary -> decimal
echo $(( 16#FF ))        # 255   hex -> decimal
echo $(( 8#17 ))         # 15    octal -> decimal
printf '%x\n' 255        # ff    decimal -> hex (%X for FF)
printf '%o\n' 8          # 10    decimal -> octal
bc <<< 'obase=2; 255'    # 11111111  decimal -> binary
```

## 6. Capturing output and errors

```bash
out=$(cmd)                       # stdout only; stderr still shows
out=$(cmd 2>&1)                  # both together
out=$(cmd 2>/dev/null) || echo "failed with $?"

errfile=$(mktemp)                # stdout and stderr separately
out=$(cmd 2> "$errfile"); status=$?
err=$(< "$errfile"); rm -f "$errfile"
```

`$(< file)` reads a file without running `cat`.

## 7. Never execute data

```bash
source app.conf        # DANGER: runs every line as bash code
eval "$line"           # DANGER: same

declare -A conf        # safe: parse it
while IFS='=' read -r key value; do
    [[ -z $key || $key == \#* ]] && continue
    conf[$key]=$value
done < app.conf
```

A config line like `name=$(rm -rf ~)` is harmless text when parsed, and a
disaster when sourced. The same goes for user input: never build a command
string and `eval` it; pass arguments as separate words (`cmd "$arg"`), or
collect them in an array (`args+=(--flag "$v")`; `cmd "${args[@]}"`).

## 8. Subshells

`( ... )` runs commands in a **copy** of the shell. Variables, `cd`, `set`
options and traps changed inside are gone afterwards:

```bash
count=1
( count=2; cd /tmp )     # changes stay inside
echo "$count $PWD"       # 1 /where/you/were
(cd build && make)       # a temporary cd, very common
```

Pipelines, `$(...)` and `&` jobs are subshells too. `{ ...; }` groups
commands **without** a subshell.

## 9. A script template

```bash
#!/usr/bin/env bash
# name.sh - one line saying what it does
set -euo pipefail

readonly SCRIPT=${0##*/}
readonly SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

usage() {
    cat <<EOF
usage: $SCRIPT [-h] [-v] FILE...
What it does, in a sentence or two.

  -h   show this help
  -v   verbose
EOF
}

log() { echo "[$(date +%T)] $*" >&2; }
die() { echo "error: $*" >&2; exit 1; }

cleanup() { rm -rf "${tmpdir:-}"; }

main() {
    local verbose=0 opt
    while getopts ':hv' opt; do
        case $opt in
            h) usage; exit 0 ;;
            v) verbose=1 ;;
            *) usage >&2; exit 2 ;;
        esac
    done
    shift $((OPTIND - 1))
    (( $# > 0 )) || { usage >&2; exit 1; }

    tmpdir=$(mktemp -d)
    trap cleanup EXIT

    local f
    for f in "$@"; do
        [[ -f $f ]] || die "$f not found"
        (( verbose )) && log "processing $f"
        # ... the real work ...
    done
}

main "$@"
```

Why `main "$@"` at the end: bash reads a script as it runs it. With
everything inside functions, the whole file has been read before anything
happens, so editing it while it runs can't break it, and the top of the
file reads like a table of contents.

## 10. Debugging

```bash
bash -n script.sh          # syntax check only, runs nothing
bash -x script.sh          # trace: print each command before running it
set -x; ...; set +x        # trace only a part
PS4='+ ${BASH_SOURCE##*/}:${LINENO}: '   # show file:line in the trace
shellcheck script.sh       # lint: catches quoting bugs and much more
trap 'echo "failed at line $LINENO: $BASH_COMMAND" >&2' ERR
```

`shellcheck` is installed in the lab. Run it on every exercise you write:
most of its warnings are real bugs.

## Cheat sheet

| Want | Write |
|------|-------|
| fail fast | `set -euo pipefail` |
| optional arg under -u | `${1:-}` |
| short options | `getopts ':vn:h' opt` + `shift $((OPTIND-1))` |
| long options | `while (( $# )); do case $1 in ... esac; done` |
| octal trap | `$(( 10#$n ))` |
| base conversion | `$((2#1010))`, `printf '%x'`, `bc <<< 'obase=2;N'` |
| stderr into a variable | `out=$(cmd 2>"$f"); err=$(<"$f")` |
| config file | parse with `while IFS='=' read -r k v`, never `source` |
| temporary cd | `(cd dir && cmd)` |
| trace / lint | `bash -x`, `shellcheck` |

See also: `help set`, `help getopts`, `man bash`, https://www.shellcheck.net/wiki/
