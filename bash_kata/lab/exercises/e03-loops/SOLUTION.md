# Solution: loops

```bash
# q1.sh
for i in {1..10}; do
    echo "$i"
done

# q2.sh
for f in logs/*.log; do
    echo "${f##*/}"
done

# q3.sh
while IFS= read -r host; do
    [[ -z $host ]] && continue
    echo "ping $host"
done < servers.txt

# q4.sh
n=10
while (( n >= 1 )); do
    echo "$n"
    ((n--))
done
echo "Liftoff!"

# q5.sh
for i in {1..5}; do
    for j in {1..5}; do
        echo "$i x $j = $((i * j))"
    done
done

# q6.sh
for i in {1..20}; do
    (( i > 15 )) && break
    (( i % 2 == 0 )) && continue
    echo "$i"
done

# q7.sh
for ((i = 0; i <= 20; i += 2)); do
    echo "$i"
done

# q8.sh
n=1
until (( n > 1000 )); do
    echo "$n"
    ((n *= 2))
done

# q9.sh
n=0
for arg in "$@"; do
    ((n++))
    echo "$n: $arg"
done

# q10.sh
tail -n +2 inventory.csv | while IFS=, read -r name count; do
    [[ $count == 0 ]] && echo "$name"
done
```

## Why

- `IFS= read -r` keeps leading spaces and backslashes as they are; without
  `-r`, `\t` in a line would turn into `t`.
- `"$@"` (with quotes) gives one word per argument. `$@` or `$*` without
  quotes splits `"b c"` into two words.
- In q10 the `while` loop runs in a **subshell** because it is on the right
  of a pipe. That is fine here, but a variable set inside it is gone after
  the loop. Use `done < <(tail -n +2 inventory.csv)` when you need it.
- `(( ... ))` is arithmetic: no `$` needed on variables, and `0` is false,
  so `(( n ))` reads as "n is not zero".
