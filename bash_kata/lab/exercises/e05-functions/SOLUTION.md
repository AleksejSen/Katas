# Solution: functions

```bash
# q1.sh
greet() {
    echo "Hello, World!"
}
greet
greet

# q2.sh
greet_person() {
    echo "Hello, $1!"
}
for name in "$@"; do
    greet_person "$name"
done

# q3.sh
add() {
    echo $(( $1 + $2 ))
}
add "$1" "$2"

# q4.sh
is_even() {
    (( $1 % 2 == 0 ))
}
if is_even "$1"; then echo "$1 is even"; else echo "$1 is odd"; fi

# q5.sh
counter() {
    local count=0
    ((count++))
    echo "$count"
}
count=100
counter
counter
echo "$count"

# q6.sh
greet() {
    local name=${1:-Guest}
    echo "Hello, $name!"
}
greet "$@"

# q7.sh
factorial() {
    if (( $1 <= 1 )); then
        echo 1
    else
        echo $(( $1 * $(factorial $(( $1 - 1 ))) ))
    fi
}
factorial "$1"

# q8.sh
max() {
    local m=$1 n
    shift
    for n in "$@"; do
        (( n > m )) && m=$n
    done
    echo "$m"
}
max "$@"

# q10.sh
source "$(dirname "$0")/mathlib.sh"
for n in "$@"; do
    if is_prime "$n"; then p=prime; else p="not prime"; fi
    echo "$n: square $(square "$n"), cube $(cube "$n"), $p"
done
```

`mathlib.sh`:

```bash
cat > mathlib.sh <<'EOF'
# mathlib.sh - small math helpers. Source it: source mathlib.sh

square() { echo $(( $1 * $1 )); }

cube() { echo $(( $1 * $1 * $1 )); }

sum() {
    local total=0 n
    for n in "$@"; do (( total += n )); done
    echo "$total"
}

is_prime() {
    local n=$1 d
    (( n < 2 )) && return 1
    for (( d = 2; d * d <= n; d++ )); do
        (( n % d == 0 )) && return 1
    done
    return 0
}
EOF
```

## Why

- A function's **output** (what it echoes) is its result; capture it with
  `$(func ...)`. Its **return status** (0-255) is for success/failure, used
  with `if func`.
- Without `local`, a variable set in a function is global and overwrites the
  caller's variable of the same name (q5 would print 100 → 1).
- In q8, `(( n > m )) && m=$n` as the **last** line of the loop body would
  make the function return 1 when the last number is not bigger. Here
  `echo` comes last, so the status is 0.
- `source` (or `.`) runs a file **in the current shell**, so its functions
  become available. A library should only define things.
