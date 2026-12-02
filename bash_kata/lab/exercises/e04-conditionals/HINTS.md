# Hints: conditionals

1. `if (( $1 > 0 )); then ... elif (( $1 < 0 )); then ... else ... fi`
2. `[[ -e $1 ]]`
3. `[[ $1 == "$2" ]]`. Quote the right side, or it is used as a pattern.
4. Numbers: `(( a > b ))` or `[[ $a -gt $b ]]`. `[[ $a > $b ]]` compares text.
5. `[[ -f $1 && -r $1 ]]`
6. `case ${1,,} in y|yes) ...;; n|no) ...;; *) ...; exit 2;; esac`.
   `${1,,}` makes it lowercase first.
7. `(( $1 >= 10 && $1 <= 20 ))`
8. Test `-L` **first**: `-f` follows symlinks. Then `-d`, then `-f` with
   `-s` (size > 0) to tell empty and non-empty apart.
9. `[[ ! -d $1 ]]`, then `[[ -w $1 ]]`. Nest an `if` or use `elif`.
10. `[[ -z $1 ]]`, then `case $1 in *.sh) ...;; *.log|*.txt) ...;;` and for
    the backup: `[[ $1 =~ ^backup-[0-9]{4}-[0-9]{2}-[0-9]{2}\.tar\.gz$ ]]`.
