# Learn: functions

A function is a named block of commands. It behaves like a small command of
its own: it takes arguments, prints output, and ends with an exit status.

---

## 1. Defining and calling

```bash
greet() {                 # the usual form
    echo "Hello, World!"
}

function greet {          # bash-only form, same thing
    echo "Hello, World!"
}

greet() { echo "Hi"; }    # one line: spaces after {, ; before }

greet                     # call it like a command (no parentheses!)
```

A function must be **defined before** the line that calls it runs.

## 2. Arguments

Inside a function, `$1`, `$2`, `$@`, `$#` are the **function's** arguments,
not the script's:

```bash
greet_person() {
    echo "Hello, $1! You gave me $# argument(s)."
}
greet_person Ada             # Hello, Ada! You gave me 1 argument(s).
greet_person "Grace Hopper"  # one argument with a space

show_all() {
    local a
    for a in "$@"; do echo "[$a]"; done
}
show_all "$@"                # pass the script's arguments on
```

`$0` stays the script name. Use `${FUNCNAME[0]}` for the function's name.

### Optional arguments and checks

```bash
greet() {
    local name=${1:-Guest}           # default
    echo "Hello, $name!"
}

backup() {
    local src=${1:?backup: need a source}   # required: error + return
    local dst=${2:-/tmp}
    cp -r "$src" "$dst"
}
```

### shift

`shift` drops `$1` and moves everything down: handy for "first argument is
special, the rest are a list".

```bash
max() {
    local m=$1 n
    shift
    for n in "$@"; do (( n > m )) && m=$n; done
    echo "$m"
}
```

## 3. Output vs return status

A function has **two** results, used for different things:

| | How to set | How to use |
|--|-----------|-----------|
| **output** (any text) | `echo`, `printf` | `result=$(func args)` |
| **status** (0-255) | `return N`, or the last command's status | `if func; then`, `$?` |

```bash
add() { echo $(( $1 + $2 )); }        # result as output
sum=$(add 3 4)                         # 7

is_even() { (( $1 % 2 == 0 )); }       # result as status
if is_even 4; then echo even; fi

file_ok() {
    [[ -f $1 ]] || return 1            # early exit, failure
    [[ -r $1 ]] || return 2            # a different failure code
    return 0
}
file_ok /etc/passwd; echo "status $?"
```

`return` is **not** for values: `return 300` wraps around, and `return
"text"` is an error. Print values; return success or failure.

Messages for the user (errors, progress) go to **stderr** so they don't end
up in `$(...)`:

```bash
get_port() {
    echo "looking up port..." >&2      # shown, not captured
    echo 8080                          # the result
}
port=$(get_port)
```

## 4. local variables

Variables in bash are **global** by default, also inside functions:

```bash
count=100
bad()  { count=1; }
good() { local count=1; }
good; echo "$count"     # 100
bad;  echo "$count"     # 1   (bad overwrote it)
```

Declare every helper variable with `local`. `local` also works with
options: `local -i n=0`, `local -a list=()`.

A function **can** set globals on purpose (for example to return several
values), but say so in a comment.

## 5. Recursion

A function may call itself. Each call has its own `local` variables:

```bash
factorial() {
    local n=$1
    if (( n <= 1 )); then
        echo 1
    else
        echo $(( n * $(factorial $(( n - 1 ))) ))
    fi
}
factorial 5     # 120
```

Each `$(...)` starts a subshell, so deep recursion is slow. A loop is
usually the better tool in bash; recursion fits trees (directories).

## 6. Arrays as arguments

You can't pass an array as one argument; pass its **elements**:

```bash
print_all() {
    local item
    for item in "$@"; do echo "- $item"; done
}
fruits=(apple "passion fruit" kiwi)
print_all "${fruits[@]}"

# or by name (bash 4.3+): a "nameref"
print_named() {
    local -n arr=$1          # arr is now another name for the array
    echo "${#arr[@]} items: ${arr[*]}"
}
print_named fruits
```

## 7. Libraries: source

Put shared functions in a file and load it with `source` (or `.`). The file
runs **in the current shell**, so its functions and variables stay:

```bash
# lib/log.sh
log()  { echo "[$(date +%T)] $*" >&2; }
die()  { log "ERROR: $*"; exit 1; }

# main script
source "$(dirname "$0")/lib/log.sh"    # path relative to the script itself
log "starting"
[[ -f config ]] || die "no config"
```

A library should only **define** things: no output and no work at the top
level. A common guard lets a file be both a library and a script:

```bash
main() { echo "running as a script"; }
[[ ${BASH_SOURCE[0]} == "$0" ]] && main "$@"   # only when run, not sourced
```

## 8. Inspecting

```bash
type greet         # greet is a function ... (and shows it)
declare -f greet   # print the definition
declare -F         # list all function names
unset -f greet     # remove it
```

## Cheat sheet

| Want | Write |
|------|-------|
| define | `name() { ...; }` |
| argument / all / count | `$1` / `"$@"` / `$#` |
| default | `local x=${1:-def}` |
| result as text | `echo` in the function, `v=$(name)` |
| success / failure | `return 0` / `return 1`, `if name; then` |
| private variable | `local v` |
| drop first argument | `shift` |
| load a library | `source file.sh` |

See also: `help function`, `help local`, `help return`, `help source`.
