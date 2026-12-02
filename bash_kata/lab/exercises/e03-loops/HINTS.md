# Hints: loops

1. `for i in {1..10}; do echo "$i"; done`
2. `for f in logs/*.log`, then strip the directory: `${f##*/}` or `basename`.
3. `while IFS= read -r host; do ... done < servers.txt`. Skip empty lines
   with `[[ -z $host ]] && continue`.
4. Start a counter at 10, loop `while (( n >= 1 ))`, decrement with `((n--))`.
5. A `for i` loop with a `for j` loop inside. Arithmetic: `$((i * j))`.
6. `(( i % 2 == 0 )) && continue` and `(( i > 15 )) && break`.
7. `for ((i = 0; i <= 20; i += 2))`
8. `n=1; until (( n > 1000 )); do echo "$n"; ((n *= 2)); done`
9. `"$@"` keeps each argument whole. Keep a counter: `n=0` and `((n++))`.
10. `while IFS=, read -r name count`. Skip the first line with `tail -n +2`
    or a `first` flag, then test `[[ $count == 0 ]]`.
