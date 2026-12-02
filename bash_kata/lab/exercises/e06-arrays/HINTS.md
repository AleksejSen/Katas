# Hints: arrays

1. `${nums[0]}`, `${nums[2]}`, `${nums[-1]}`, `${nums[*]}` (or `"${nums[@]}"` in echo).
2. `args=("$@")`, then `${#args[@]}` and a loop over `"${args[@]}"`.
3. `colors=()`, then `colors+=(red)` ...
4. `unset 'nums[2]'`. The indexes: `${!nums[@]}`. Unset does not renumber.
5. `${nums[@]:2:4}`: start at index 2, take 4.
6. `mapfile -t lines < hosts.txt`. `-t` removes the newline at the end of
   each line. Print with `printf '%s\n' "${lines[-1]}"`: echo is fine too,
   but quote it, or the tab and double space get squeezed.
7. `declare -A owner`, then `while IFS=, read -r svc who; do owner[$svc]=$who; done < <(tail -n +2 owners.csv)`.
   Default: `${owner[$1]:-unknown}`.
8. Loop and compare with `[[ $t == "$1" ]]`. Joining into one string and
   using a pattern breaks on "carol".
9. `mapfile -t sorted < <(printf '%s\n' "$@" | sort -n)`
10. `c=("${a[@]}" "${b[@]}")`
