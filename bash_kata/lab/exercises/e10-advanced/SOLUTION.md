# Solution: advanced

```bash
# q1.sh
set -euo pipefail
echo "hello, ${1:-nobody}"
mkdir /proc/x
echo unreachable

# q2.sh
usage() { echo "usage: q2.sh [-v] [-n NUM] WORD..."; }
verbose=0 count=1
while getopts ':vn:h' opt; do
    case $opt in
        v) verbose=1 ;;
        n) count=$OPTARG ;;
        h) usage; exit 0 ;;
        *) usage >&2; exit 2 ;;
    esac
done
shift $((OPTIND - 1))
echo "verbose=$verbose count=$count words=$*"

# q3.sh
file='' verbose=0
while (( $# )); do
    case $1 in
        -f|--file)
            if (( $# < 2 )); then echo "error: --file needs a value" >&2; exit 2; fi
            file=$2; shift 2 ;;
        -v|--verbose) verbose=1; shift ;;
        --) shift; break ;;
        *) break ;;
    esac
done
echo "file=$file verbose=$verbose rest=$*"

# q4.sh
for a in "$@"; do
    if [[ $a =~ ^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$ ]]; then
        kind=email
    elif [[ $a =~ ^\+?[0-9]{7,15}$ ]]; then
        kind=phone
    elif [[ $a =~ ^https?://.+ ]]; then
        kind=url
    else
        kind=invalid
    fi
    echo "$a: $kind"
done

# q5.sh
bc <<< 'obase=2; 255'
echo $((2#1010))
echo $((16#FF))
printf '%x\n' 255

# q6.sh
declare -A month=([1]=January [2]=February [3]=March [4]=April [5]=May [6]=June
                  [7]=July [8]=August [9]=September [10]=October [11]=November [12]=December)
if [[ $1 =~ ^[0-9]+$ ]] && [[ -n ${month[$((10#$1))]:-} ]]; then
    echo "${month[$((10#$1))]}"
else
    echo "invalid month"
    exit 1
fi

# q7.sh
run() {
    local errfile out err status
    errfile=$(mktemp)
    out=$("$@" 2> "$errfile")
    status=$?
    err=$(< "$errfile")
    rm -f "$errfile"
    if (( status == 0 )); then
        echo "OK: $out"
    else
        echo "FAIL($status): $err"
    fi
    return "$status"
}
run echo hi
run ls /nonexistent
run printf ''
echo done

# q8.sh
count=1
(
    count=2
    echo "inside: $count"
    cd /tmp
)
echo "outside: $count"
pwd

# q9.sh
declare -A conf
while IFS='=' read -r key value; do
    [[ -z $key || $key == \#* ]] && continue
    conf[$key]=$value
done < app.conf
for k in "${!conf[@]}"; do
    printf '%s=%s\n' "$k" "${conf[$k]}"
done | sort

# q10.sh
#!/usr/bin/env bash
# q10.sh - count the lines of files
set -euo pipefail

usage() {
    cat <<EOF
usage: q10.sh [-h] FILE...
Print the number of lines of each FILE.
EOF
}

die() { echo "error: $*" >&2; exit 1; }

main() {
    if [[ ${1:-} == -h ]]; then usage; exit 0; fi
    if (( $# == 0 )); then usage >&2; exit 1; fi
    local f
    for f in "$@"; do
        [[ -f $f ]] || die "$f not found"
        echo "$f: $(wc -l < "$f") lines"
    done
}

main "$@"
```

## Why

- `set -e` stops at the first failing command (with exceptions: commands in
  `if`, `while`, `&&`/`||` lists). `set -u` makes unset variables an error,
  so optional ones need `${1:-}`. `pipefail` makes a pipeline fail when any
  part fails.
- The leading `:` in `getopts ':vn:h'` turns on silent mode: getopts prints
  no messages of its own and you handle errors in the `*)` branch. `n:`
  means `-n` takes a value (`$OPTARG`).
- `08` in `$(( ))` is an error ("value too great for base"): a leading 0
  means octal. `10#08` forces base 10.
- In q9, `source app.conf` would **run** `$(touch /tmp/pwned)`. Config
  files are data: parse them, never execute them.
- `main "$@"` at the very end means bash has read the whole file before
  anything runs, so editing the script while it runs can't break it.
