# Learn: bash basics

A bash script is just the commands you would type, saved in a file, plus
**decisions** (`if`, `case`), **repetition** (loops) and **reuse**
(functions). This guide covers those building blocks. e27 adds arrays,
`printf`, here-documents, expansions and I/O; e28 turns them into robust
admin tools.

---

## 1. A script file

```bash
#!/usr/bin/env bash          # line 1: the "shebang": which program runs this file
# hello.sh - say hello       # comments start with #
echo "hello, $USER"
```

```bash
chmod +x hello.sh            # make it executable (once)
./hello.sh                   # run it: ./ because the current directory isn't in PATH
bash hello.sh                # or: run it with bash explicitly (no chmod needed)
bash -x hello.sh             # trace: prints every command before running it (debugging!)
```

Use `#!/usr/bin/env bash` or `#!/bin/bash`, not `#!/bin/sh`: on Debian and
Ubuntu, `sh` is **dash**, which has no `[[ ]]`, arrays or `(( ))`.

## 2. Variables and quoting

```bash
name="web01"                 # NO spaces around =   (name = x runs a command called "name")
port=8080
echo "$name:$port"           # use with $
echo "${name}-backup"        # braces when letters follow: $name-backup would also work, ${name}backup needs them
files=$(ls /etc | wc -l)     # command substitution: the output of a command
today=$(date +%F)
readonly MAX=10              # constant
unset name                   # delete
```

**Quoting rules** (the source of most bash bugs):

| Form | `$var` and `$(cmd)` | Spaces and `*` |
|---|---|---|
| `"double quotes"` | expanded | kept as they are |
| `'single quotes'` | **not** expanded, literal | kept |
| unquoted `$var` | expanded | **split into words, `*` expanded to file names** |

```bash
file="my report.txt"
rm $file          # WRONG: tries to remove "my" and "report.txt"
rm "$file"        # right
echo '$HOME'      # prints $HOME
echo "$HOME"      # prints /home/student
```

**Rule: always put `"$var"` in double quotes**, unless you know why not.
(Inside `[[ ]]` and `(( ))` it's not needed, but it doesn't hurt.)

Useful expansions:

```bash
${var:-default}    # value, or "default" if unset/empty
${#var}            # length
${var#prefix}      # remove the shortest prefix match   (## longest)
${var%suffix}      # remove the shortest suffix match   (%% longest)
${f##*/}           # basename: /var/log/syslog → syslog
${f%/*}            # dirname:  /var/log/syslog → /var/log
${f%.gz}           # strip .gz
${var/old/new}     # replace first match  (// all)
${var^^} ${var,,}  # UPPER / lower case
```

The complete set, with the edge cases, is in e27 LEARN section 5.

## 3. Script arguments and special variables

```bash
./deploy.sh web01 "two words" 3
```

| Variable | Value here |
|---|---|
| `$0` | `./deploy.sh` (the script) |
| `$1` `$2` `$3` | `web01`, `two words`, `3` |
| `$#` | `3`: the number of arguments |
| `"$@"` | all arguments, **each one kept separate**: use this to pass them on |
| `"$*"` | all arguments joined into one string |
| `$?` | exit status of the **last** command (0 = success) |
| `$$` | PID of the script |
| `$!` | PID of the last background job |

```bash
shift              # drop $1; $2 becomes $1, ... ($# decreases by 1)
shift 2            # drop two
for arg in "$@"; do echo "[$arg]"; done    # [web01] [two words] [3]
```

## 4. Exit status: the basis of every condition

Every command returns a number: **0 = success/true**, anything else =
failure/false. `if`, `while`, `&&` and `||` all look at this number. There
are no real booleans in bash.

```bash
grep -q root /etc/passwd
echo $?                       # 0: found
grep -q nobodyxyz /etc/passwd
echo $?                       # 1: not found

mkdir /backup && echo "created"          # && : run the second only if the first SUCCEEDED
cd /nope || echo "cd failed"             # || : run the second only if the first FAILED
cd /srv/app || exit 1                    # the classic guard
true; false                              # commands that just return 0 / 1
exit 3                                   # end the script with status 3
```

## 5. `if`

```bash
if COMMAND; then
    ...                       # COMMAND exited 0
elif OTHER_COMMAND; then
    ...
else
    ...
fi
```

The condition is **any command**. Very often that command is a test
(`[[ ... ]]`), but it doesn't have to be:

```bash
if grep -q "^$user:" /etc/passwd; then echo "exists"; fi
if ping -c1 -W1 db01 &>/dev/null; then echo up; else echo down; fi
if ! systemctl is-active -q nginx; then echo "nginx down"; fi     # ! negates
```

One-liners: `[[ -f $f ]] && echo exists`. That's fine for short things,
but `if` is clearer.

## 6. The three kinds of brackets

| Syntax | What it is | Use for |
|---|---|---|
| `[ ... ]` | the old `test` command (POSIX, also in `sh`) | portable scripts; needs quotes everywhere |
| `[[ ... ]]` | bash keyword: safer, more features | **file and string tests in bash** |
| `(( ... ))` | arithmetic | **number comparisons and calculations** |

```bash
[ -f "$file" ]              # must quote: [ -f $file ] breaks if $file is empty or has spaces
[[ -f $file ]]              # no word splitting inside [[ ]]
(( count > 10 ))            # numbers, with < > == like in C, no $ needed
```

**Spaces matter**: `[[ -f $f ]]` works, `[[-f $f]]` doesn't. Brackets are
words, so they need spaces around them.

### File tests

| Test | True if |
|---|---|
| `-e PATH` | exists (anything) |
| `-f PATH` | regular file |
| `-d PATH` | directory |
| `-L PATH` | symbolic link (`-h` too) |
| `-s PATH` | exists and is **not empty** (size > 0) |
| `-r` / `-w` / `-x PATH` | readable / writable / executable **by you** |
| `-b` / `-c` | block / character device (`/dev/sda`, `/dev/null`) |
| `-p` / `-S` | named pipe / socket |
| `-O` / `-G` | owned by you / by your group |
| `A -nt B` / `A -ot B` | A is newer / older than B (modification time) |

`-e`, `-f`, `-d`, `-r` ... **follow symlinks**: for a link to a file `-f`
is true, and for a broken link `-e` is false. Test `-L` first when you
care about links.

```bash
[[ -d /backup ]] || mkdir -p /backup
[[ -r $config ]] || { echo "cannot read $config" >&2; exit 1; }
[[ -s $log ]] && echo "log has content"
[[ $src -nt $dst ]] && cp "$src" "$dst"      # copy only if newer
```

### String tests

| Test | True if |
|---|---|
| `-z $s` | empty (zero length) |
| `-n $s` | not empty |
| `$a == $b` | equal (in `[[ ]]`, the right side is a **pattern** unless quoted) |
| `$a != $b` | not equal |
| `$s == *.log` | matches a glob pattern |
| `$s =~ regex` | matches an extended regex (captures in `BASH_REMATCH`) |
| `$a < $b` / `$a > $b` | sorts before / after (**text** order!) |

```bash
[[ -z $1 ]] && { echo "usage: $0 NAME" >&2; exit 2; }
[[ $answer == [yY]* ]] && echo "yes"            # pattern: y, Y, yes, Yes, ...
[[ $file == *.tar.gz ]] && tar -xzf "$file"
[[ $ip =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)\.([0-9]+)$ ]] && echo "first octet ${BASH_REMATCH[1]}"
[[ $n =~ ^-?[0-9]+$ ]] || echo "not an integer"
[[ $a == "$b" ]]     # quoted right side: compared literally, no pattern
```

### Number tests

| In `[[ ]]` / `[ ]` | In `(( ))` | Meaning |
|---|---|---|
| `-eq` | `==` | equal |
| `-ne` | `!=` | not equal |
| `-lt` | `<` | less than |
| `-le` | `<=` | less or equal |
| `-gt` | `>` | greater than |
| `-ge` | `>=` | greater or equal |

```bash
[[ $count -gt 10 ]]       # numeric
(( count > 10 ))          # the same, easier to read
[[ 10 < 3 ]]              # TRUE! text comparison: "1" sorts before "3"
(( 10 < 3 ))              # false: numbers
```

### Combining

```bash
[[ -f $f && -r $f ]]             # and (inside [[ ]])
[[ $x == a || $x == b ]]         # or
[[ ! -d $dir ]]                  # not
(( n > 0 && n < 100 ))
[ -f "$f" ] && [ -r "$f" ]       # with [ ], combine outside the brackets
```

## 7. `case`: match one value against patterns

Clearer than a long `if`/`elif` chain when you compare **one** value:

```bash
case $1 in
    start)            systemctl start app ;;
    stop|halt)        systemctl stop app ;;      # | = or
    restart)
        systemctl stop app
        systemctl start app
        ;;
    -h|--help)        usage ;;
    *.log | *.log.[0-9]*) echo "a log file" ;;    # glob patterns
    [0-9]*)           echo "starts with a digit" ;;
    "")               echo "empty" ;;
    *)                echo "unknown: $1" >&2; exit 2 ;;   # default: everything else
esac
```

- Patterns are **globs** (`*`, `?`, `[abc]`), not regexes.
- The **first** matching pattern wins. Put specific ones first and `*)`
  last.
- Each branch ends with `;;`.

## 8. Loops

### `for` over a list

```bash
for host in web01 web02 db01; do
    echo "checking $host"
done
```

The variable takes each word in turn. The list can come from anywhere:

```bash
for f in /var/log/*.log; do ...; done       # files (a glob): safe with spaces, use "$f" inside
for arg in "$@"; do ...; done               # the script's arguments
for i in {1..5}; do ...; done               # a range (no variables inside {})
for i in $(seq 1 "$n"); do ...; done        # a range with a variable
for user in $(cut -d: -f1 /etc/passwd); do ...; done   # words of a command's output (no spaces in items!)
```

If a glob matches **nothing**, the loop runs once with the pattern itself
(`/var/log/*.log`). Guard with `[[ -e $f ]] || continue`, or turn on
`shopt -s nullglob` (no match → empty list).

### C-style `for`

```bash
for ((i = 1; i <= 10; i++)); do      # start; condition; step
    echo "$i"
done
for ((i = 10; i > 0; i -= 2)); do echo "$i"; done   # 10 8 6 4 2
```

Use it when you need a counter, especially with a variable limit.

### `while`: repeat while a condition is true

```bash
n=3
while (( n > 0 )); do        # checked BEFORE each round
    echo "$n"
    n=$((n - 1))             # change something, or it never ends
done

while ! ping -c1 -W1 db01 &>/dev/null; do    # wait until a host is up
    sleep 2
done

while true; do               # endless: leave with break (or Ctrl+C)
    ...
done
```

### `until`: repeat until a condition becomes true

`until X` = `while ! X`. It reads naturally for "wait for" and "retry":

```bash
until systemctl is-active -q postgresql; do
    echo "waiting for postgres..."
    sleep 1
done

tries=0
until curl -sf http://localhost:8080/health; do
    tries=$((tries + 1))
    (( tries >= 5 )) && { echo "giving up"; exit 1; }
    sleep 2
done
```

### `while read`: process a file or output line by line

**The** way to handle lines (not `for line in $(cat file)`, which splits
on spaces):

```bash
while read -r line; do
    echo "got: $line"
done < file.txt                       # input from a file: AFTER done

while read -r host port; do           # split each line into fields (on whitespace)
    echo "$host → ${port:-22}"
done < hosts.txt

while IFS=: read -r user _ uid _; do  # split on ':' instead (IFS = the separator)
    echo "$user $uid"
done < /etc/passwd

ss -tln | while read -r state _ _ local _; do   # from a command
    echo "$local"
done

while read -r line || [[ -n $line ]]; do ...; done < file   # also the last line without a newline
```

- `-r`: don't treat backslashes as escapes. Always use it.
- The last variable gets the **rest** of the line: `read -r first rest`.
- Leading and trailing spaces are removed (use `IFS= read -r line` to keep them).
- `cmd | while read ...; do count=...; done`: the loop runs in a
  **subshell**, so variables set inside are gone afterwards. Use
  `done < <(cmd)` instead when you need them.

### `break` and `continue`

```bash
for f in *.log; do
    [[ -s $f ]] || continue      # skip this round, go to the next item
    [[ $f == stop.log ]] && break    # leave the loop completely
    gzip "$f"
done
```

`break 2` / `continue 2` act on the second enclosing loop (nested loops).

## 9. Arithmetic

```bash
a=7 b=2
echo $((a + b)) $((a - b)) $((a * b)) $((a / b)) $((a % b)) $((a ** b))   # 9 5 14 3 1 49
n=$((n + 1))          # increment (safe everywhere)
(( n++ ))             # also increments; careful with set -e when n was 0
(( total += size ))
(( a > b )) && echo bigger
echo $(( (a + b) / 2 ))
echo "scale=2; 7 / 2" | bc     # decimals: bash only does integers → bc or awk
```

Inside `$(( ))` and `(( ))` variables don't need `$`. A leading zero
means **octal**: `$((08))` is an error. Use `$((10#08))`.

## 10. Functions

```bash
greet() {                           # define (before you call it)
    local name=$1                   # local: only exists inside the function
    local greeting=${2:-hello}
    echo "$greeting, $name"
}

greet alice                         # call: like a command, arguments are $1 $2 ...
greet bob hi
msg=$(greet carol)                  # capture its OUTPUT: how functions "return" values

is_number() {
    [[ $1 =~ ^[0-9]+$ ]]            # the function's exit status = the last command's
}
if is_number "$x"; then ...; fi     # use it as a condition

check_disk() {
    local pct
    pct=$(df --output=pcent / | tail -n1 | tr -dc 0-9)
    (( pct < 90 )) && return 0      # return: leave with a STATUS (0-255), not a value
    echo "disk at $pct%" >&2
    return 1
}
```

- **Output** (`echo`) is how you return data; `return N` is for
  success/failure.
- Without `local`, variables are **global** and overwrite the caller's.
- Inside a function, `$1`, `$@` and `$#` are the **function's** arguments,
  not the script's.

## 11. Reading input

```bash
read -r -p "Hostname: " host           # prompt and read one line
read -r -s -p "Password: " pw; echo    # -s: don't echo (passwords)
read -r -t 10 -p "Continue? [y/N] " a || a=n    # time-out after 10 s
[[ $a == [yY]* ]] || exit 0
```

Scripts run by cron or systemd have no keyboard: prefer arguments
(`$1`) over `read` for anything automated.

## 12. Debugging

```bash
bash -x script.sh             # print each command as it runs (with + prefix)
set -x; ...; set +x           # only around a part of the script
bash -n script.sh             # syntax check only, runs nothing
shellcheck script.sh          # finds bugs and bad habits (e28)
echo "DEBUG: n=$n" >&2        # quick prints to stderr
```

## Cheat sheet

**Conditions**

| Code | Meaning |
|---|---|
| `if cmd; then ...; elif ...; else ...; fi` | branch on exit status |
| `[[ -e/-f/-d/-L/-s/-r/-w/-x P ]]` | file tests |
| `[[ -z $s ]]` / `[[ -n $s ]]` | empty / not empty |
| `[[ $a == $b ]]`, `!=`, `== *.log` | string equal, pattern |
| `[[ $s =~ ^[0-9]+$ ]]` | regex |
| `(( a < b ))` / `[[ $a -lt $b ]]` | numbers |
| `&&`, `\|\|`, `!` | and, or, not |
| `case $x in a\|b) ...;; *) ...;; esac` | pattern switch |

**Loops**

| Code | Use for |
|---|---|
| `for x in a b c; do ...; done` | a fixed list |
| `for f in dir/*; do ...; done` | files |
| `for a in "$@"; do ...; done` | arguments |
| `for ((i=0; i<n; i++)); do ...; done` | counting |
| `while cond; do ...; done` | repeat while true |
| `until cond; do ...; done` | repeat until true (retry, wait) |
| `while read -r a b; do ...; done < file` | lines of a file |
| `... done < <(cmd)` | lines of a command, variables survive |
| `continue` / `break` | next round / leave |

**Values**

| Code | Gives |
|---|---|
| `"$var"`, `"${var}x"` | value (always quote) |
| `$(cmd)` | command output |
| `$((a + b))` | arithmetic |
| `${v:-def}`, `${#v}`, `${f##*/}`, `${f%.gz}` | default, length, basename, strip |
| `$1 $# "$@" $? $0` | args, count, all args, last status, script |
| `f() { local x=$1; echo ...; }` | function with a local variable |
