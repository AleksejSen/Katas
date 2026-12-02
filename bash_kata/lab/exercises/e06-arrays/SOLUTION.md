# Solution: arrays

```bash
# q1.sh
nums=(10 20 30 40 50)
echo "${nums[0]}"
echo "${nums[2]}"
echo "${nums[-1]}"
echo "${nums[*]}"

# q2.sh
args=("$@")
echo "${#args[@]}"
for a in "${args[@]}"; do
    echo "[$a]"
done

# q3.sh
colors=()
colors+=(red)
colors+=(green)
colors+=(blue)
echo "${#colors[@]} colors: ${colors[*]}"

# q4.sh
nums=(1 2 3 4 5)
unset 'nums[2]'
echo "${nums[*]}"
echo "${!nums[*]}"

# q5.sh
nums=({1..10})
echo "${nums[@]:2:4}"

# q6.sh
mapfile -t lines < hosts.txt
echo "${#lines[@]} hosts"
printf '%s\n' "${lines[-1]}"

# q7.sh
declare -A owner
while IFS=, read -r svc who; do
    owner[$svc]=$who
done < <(tail -n +2 owners.csv)
echo "${owner[$1]:-unknown}"

# q8.sh
team=(alice bob "carol ann" dave)
for t in "${team[@]}"; do
    if [[ $t == "$1" ]]; then
        echo Found
        exit 0
    fi
done
echo "Not found"

# q9.sh
mapfile -t sorted < <(printf '%s\n' "$@" | sort -n)
printf '%s\n' "${sorted[@]}"

# q10.sh
a=(x y)
b=("z z" w)
c=("${a[@]}" "${b[@]}")
echo "${#c[@]}"
printf '%s\n' "${c[@]}"
```

## Why

- `"${arr[@]}"` (quoted) expands to one word **per element**, so `z z`
  stays one item. `${arr[*]}` joins them into one string (with the first
  character of `IFS`, a space by default): good for printing, wrong for
  passing on.
- `unset 'nums[2]'` leaves a **gap**: bash arrays are sparse. Quote it, or
  `nums[2]` could be read as a glob if a file named `nums2` exists.
- In q7, the `while` loop reads from `< <(...)` instead of a pipe; with
  `tail ... | while`, the loop runs in a subshell and the array would be
  empty afterwards.
- q9 lets `sort -n` do the work: bash has no built-in sort.
