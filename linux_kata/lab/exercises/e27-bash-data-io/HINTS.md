# Hints: bash data, expansion and I/O

1. `declare -A failed=()`, then `while read -r _ user action; do ...; done < "$1"`.
   Count with `failed[$user]=$(( ${failed[$user]:-0} + 1 ))`. The keys
   `"${!failed[@]}"` come out in random order, so pipe the `printf` loop
   into `sort -k2,2nr -k1,1`.
2. Read the header with one `read -r _` and the rest with
   `while IFS=, read -r host cpus mem role || [[ -n $host ]]` inside
   `{ ...; } < "$1"`. Join: `joined=$(IFS=,; echo "${hosts[*]}")`.
3. `name=${1:?usage: mkconf.sh NAME PORT [ENV]}`. Use an **unquoted**
   marker (`<<EOF`) so `$name` expands, and write `\$host` for the literal
   one. Arithmetic works inside: `$((port + 1000))`.
4. `re='^(https?)://([A-Za-z0-9.-]+)(:([0-9]+))?(/.*)?$'`, then
   `[[ $1 =~ $re ]]` (no quotes around `$re`). Count the `(`s: the port
   digits are group 4, the path group 5. `${BASH_REMATCH[2],,}`
   lower-cases.
5. `shopt -s globstar nullglob extglob` on its own line, near the top.
   `logs=(**/*.log)`. For `other`, loop over `!(*.log)` and keep only
   `[[ -f $f && ! -L $f ]]`. Hidden: `.[!.]* ..?*` (or `.*`, which skips
   `.` and `..` in bash 5.2). `cd "$1"` first, so the globs are relative.
6. `here=$(dirname "$(realpath "${BASH_SOURCE[0]}")")` then
   `source "$here/lib.sh"`. `export APP_ENV=prod`, plain `DB_PASS=s3cret`.
   `LEVEL=debug "$here/child.sh"` sets LEVEL for that command only.
   `( cd /tmp && log INFO "in $PWD" )`.
7. A helper `names() { ( shopt -s dotglob nullglob; cd "$1" && printf '%s\n' * | sort ); }`.
   `comm -23 <(names A) <(names B)` = only in A, `-13` = only in B,
   `-12` = both. Loop with `while IFS= read -r f; do ...; done < <(comm ...)`
   so a flag set in the loop survives.
8. `count=$(grep -e "$2" -- "$1" 2>/dev/null | wc -l; exit "${PIPESTATUS[0]}")`,
   then `rc=$?`. grep: 0 found, 1 not found, 2 error.
9. Check the log first: `: >> "$log" 2>/dev/null || ...`. Then
   `exec 3>&1` (save the terminal) and `exec >>"$log" 2>&1`. The summary
   goes to `>&3`. Save `rc=$?` right after `"$@"`.
10. Start: `"$here/probe.sh" "$h" & pids+=("$!")`. Collect in a second loop
    over `"$@"` with an index: `wait "${pids[i]}"`. Its status is the probe's.
11. `select action in start stop status quit; do case $action in ...`.
    An invalid number leaves `$action` **empty**: match it with `"")`.
    Put `echo bye` **after** `done`, so both quit (`break`) and Ctrl-D reach it.
12. `walk() { local dir=$1 indent=$2 entry; for entry in "$dir"/*; do ...`.
    Test `-L` before `-d` (a symlink to a dir is also `-d`). Recurse with
    `walk "$entry" "$indent  "`. Skip the literal `*` of an empty directory
    with `[[ -e $entry || -L $entry ]] || continue`. Strip a trailing slash
    from the argument: `"${1%/}"`.
13. `spawn [file dirname [info script]]/vault.sh`, then
    `expect "Username: "`, `send "$user\r"`, and so on. Finish with one
    `expect { ... }` block with branches for `"Accept the terms"`
    (`send "y\r"; exp_continue`), `-re {TOKEN=([^\r\n]+)}`
    (`puts "TOKEN=$expect_out(1,string)"; exit 0`), `"Access denied"`
    (`exit 1`) and `timeout`. Arguments: `[llength $argv]`, `[lindex $argv 0]`.
14. Every part of a pipeline runs in a subshell, so variables set inside
    `cat f | while ...` are gone after `done`. Use `done < "$1"` instead
    (or `done < <(cmd)` for a command's output). `read` returns false on a
    last line without a newline: `while IFS= read -r line || [[ -n $line ]]`.
15. `p=${p%/}`, `name=${p##*/}`. For `dir`: `[[ $p == */* ]]` decides
    between `.` and `${p%/*}`; for `/etc` that gives an empty string, so
    `dir=${dir:-/}`. Extension only if `[[ ${name:1} == *.* ]]`; then
    `ext=${name##*.}` and `base=${name%.*}`. See LEARN 5.3.
16. `prefix=${1^^}; prefix=${prefix//-/_}_`. Build the variable's name,
    then read it with indirection: `var=${prefix}PORT; port=${!var:-8080}`.
    `${!var:+ --debug}` gives the option only when set. The masked token:
    `${token:0:4}****`. Test with `WEB_API_IMAGE=x ./svc.sh web-api`.
    See LEARN 5.1, 5.2, 5.7.
