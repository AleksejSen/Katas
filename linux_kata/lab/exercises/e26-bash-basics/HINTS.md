# Hints: bash basics

1. `if [[ -L $p ]]; then ... elif [[ ! -e $p ]]; then ... elif [[ -d $p ]] ...`.
   File flags: `-L` symlink, `-e` exists, `-d` directory, `-f` regular
   file, `-s` size > 0, `-x` executable. `-e` follows symlinks, so a
   broken link "doesn't exist". That's why `-L` comes first. Check the
   argument count first: `(( $# == 1 )) || usage`.
2. Integer check: `[[ $a =~ ^-?[0-9]+$ ]]`. Compare numbers with
   `-lt`/`-gt`/`-eq` inside `[[ ]]`, or `<`/`>`/`==` inside `(( ))`. Inside
   `[[ ]]`, `<` compares **text**.
3. `case $name in .*) ... ;; *.log|*.log.[0-9]*) ... ;; ... *) ... ;; esac`.
   Patterns are globs, `|` means "or", and the first match wins.
4. Length: `${#pw}`. Contains a digit: `[[ $pw =~ [0-9] ]]` (or
   `[[ $pw == *[0-9]* ]]`). Uppercase: `[A-Z]`. Space: `*" "*`. Remember
   whether anything failed in a variable, and quote the argument
   (`"$1"`): it can contain spaces.
5. `n=$1; while (( n > 0 )); do echo "$n"; n=$((n - 1)); done`
6. `for ((i = 1; i <= n; i++)); do ... done`. Test `% 15` first.
7. `for f in "$dir"/*; do`, then `[[ -f $f && ! -L $f ]] || continue`.
   Name: `${f##*/}` or `basename "$f"`. Size: `stat -c %s "$f"`. Count
   what you printed, to know whether to print `no files`. An empty
   directory leaves the pattern itself in `$f` (or use `shopt -s nullglob`).
8. `while read -r host port || [[ -n $host ]]; do`. The `|| [[ -n $host ]]`
   catches a last line without a newline. Comments:
   `[[ -z $host || $host == \#* ]] && continue`. Default:
   `${port:-22}`.
9. `k=0; until "${cmd[@]}"; do ...; done` with `cmd=("${@:2}")`. Put the
   attempt counter and the "give up" check into the loop. `"$@"`-style
   arrays keep arguments with spaces intact.
10. `sum() { local s=0 x; for x in "$@"; do s=$((s + x)); done; echo "$s"; }`.
    Call it: `total=$(sum "$@")`. Average: `$((total / $#))`.
11. `[[ ! -e $dst || $src -nt $dst ]]`. `-nt` compares modification times;
    it is also true when DST does not exist, but say it explicitly.
12. `read -r -t 3 -p "..." answer`. `read` returns non-zero on timeout and
    at end of input, so add `|| answer=""` (keeps `set -e` scripts alive
    too). Then a `case` with `[yY]`.
