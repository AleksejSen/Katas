# Hints: variables

1. No spaces around `=`: `name=Ada`. Then `echo "My name is $name ..."`.
2. `echo "home=$HOME"`, `export MY_VAR=custom_value`. In the child command,
   use single quotes so the **child** expands `$MY_VAR`, not the parent.
3. `s=$1`, then `${#s}`, `${s/Bash/Shell}`, `${s^^}`, `${s:6:5}`.
4. `${p##*/}` (file), `${p%/*}` (dir); on the file name: `${f%.*}` and
   `${f##*.}`. `#` cuts from the front, `%` from the back; doubled = greedy.
5. `n=$(ls etc/*.conf | wc -l)`. Does `old.conf.bak` match `*.conf`?
6. `echo $(( $1 + $2 ))` ... `/` is integer division, `%` is the remainder.
7. `echo "Hello, ${1:-Guest}!"`. The `:` makes "empty" count as missing.
8. `echo "${GREETING:=Hello}"`, then `echo "$GREETING"`.
9. `name=${1:?usage: q9.sh NAME}` then `echo ok`.
10. `mkdir -p /tmp/kata-e02`, `touch "/tmp/kata-e02/$file"`. Try it without
    the quotes and look at `ls`.
