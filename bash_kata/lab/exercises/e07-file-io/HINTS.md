# Hints: file I/O

1. `echo 'Hello, File!' > out/q1.txt`, then `>>`, then `cat`.
2. `n=0; while IFS= read -r line; do ((n++)); echo "$n: $line"; done < servers.txt`
3. `ls servers.txt /nonexistent > out/q3.out 2> out/q3.err`, then
   `wc -l < file` gives just the number.
4. Unquoted `<<EOF` expands; escape the one you want literal: `\$HOME`.
5. `wc -w <<< "$1"`
6. `exec 3< servers.txt`, `read -r a <&3`, `read -r b <&3`, `exec 3<&-`.
7. `comm -13 <(sort old.txt) <(sort new.txt)`. `-1` hides lines only in
   the first file, `-3` hides lines in both.
8. `echo "[$1] ${*:2}" >> out/q8.log`, and for ERROR also `>&2`.
9. `exec > out/q9.log 2>&1` (overwrite) at the top.
10. `cat "${1:-/dev/stdin}"`, or `if (( $# )); then exec < "$1"; fi` and
    then read stdin. Upper case: `tr a-z A-Z` or `${line^^}`.
