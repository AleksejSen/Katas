# Hints: functions

1. `greet() { echo "Hello, World!"; }` then `greet` on its own line, twice.
2. Inside the function the argument is `$1`. Loop: `for n in "$@"; do greet_person "$n"; done`
3. `add() { echo $(( $1 + $2 )); }`
4. `is_even() { (( $1 % 2 == 0 )); }`: the status of the last command is
   the function's return value. Or write `return 0` / `return 1`.
5. `counter() { local count=0; ((count++)); echo "$count"; }`
6. `local name=${1:-Guest}`
7. `factorial() { if (( $1 <= 1 )); then echo 1; else echo $(( $1 * $(factorial $(( $1 - 1 ))) )); fi; }`
8. Start with `local m=$1`, then loop over the rest: `shift; for n in "$@"`.
9. Only function definitions in mathlib.sh, no calls and no `echo` at the
   top level. `is_prime`: numbers < 2 are not prime; try divisors `d` while
   `d * d <= n`.
10. `source "$(dirname "$0")/mathlib.sh"`. Capture output with
    `s=$(square "$n")`, and use `if is_prime "$n"`.
