# Hints: advanced

1. `set -euo pipefail`, then `echo "hello, ${1:-nobody}"`. Plain `$1`
   with no argument is an "unbound variable" error under `set -u`.
2. `while getopts ':vn:h' opt; do case $opt in v) ...;; n) count=$OPTARG;; h) ...; exit 0;; *) usage >&2; exit 2;; esac; done`,
   then `shift $((OPTIND - 1))` and `"$*"` for the words.
3. `while (( $# )); do case $1 in -f|--file) [[ $# -ge 2 ]] || { echo ... >&2; exit 2; }; file=$2; shift 2;; -v|--verbose) ...; shift;; --) shift; break;; *) break;; esac; done`
4. `case $a in *' '*) invalid;; *@*.*) email;; ...` or regexes:
   `[[ $a =~ ^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$ ]]`,
   `^\+?[0-9]{7,15}$`, `^https?://.+`.
5. `bc <<< 'obase=2; 255'`, `echo $((2#1010))`, `echo $((16#FF))`,
   `printf '%x\n' 255`.
6. Check `[[ $1 =~ ^[0-9]+$ ]]` first, then use `$((10#$1))`: a leading 0
   means octal in arithmetic, and `08` is not a valid octal number.
7. `out=$(cmd 2> "$errfile")`, `status=$?`. Or read stderr into a variable
   with a temp file and `$(<file)`. Without strict mode, `$?` after the
   assignment is the command's status.
8. `( count=2; echo "inside: $count"; cd /tmp )`, then `echo "outside: $count"; pwd`.
9. `while IFS='=' read -r key value; do [[ -z $key || $key == \#* ]] && continue; conf[$key]=$value; done < app.conf`.
   Print with `for k in "${!conf[@]}"; do ...; done | sort`.
10. Copy the template from LEARN section 9 and fill in `main`.
