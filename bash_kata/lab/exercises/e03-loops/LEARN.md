# Learn: loops

A loop runs the same commands again and again: once per item in a list
(`for`), or as long as a condition holds (`while`, `until`). Bash loops all
end in `done`; everything between `do` and `done` is the **body**.

---

## 1. `for` over a list

```bash
for name in alice bob carol; do     # a literal list
    echo "hello $name"
done

for i in {1..5}; do echo "$i"; done       # brace range: 1 2 3 4 5
for i in {0..20..5}; do echo "$i"; done   # with a step: 0 5 10 15 20
for i in $(seq 1 2 9); do echo "$i"; done # seq works too, also with variables
```

Brace ranges are expanded **before** variables, so `{1..$n}` does not work.
Use `seq 1 "$n"` or a C-style loop when the end is in a variable.

### Over files (globs)

```bash
for f in *.log; do
    echo "processing $f"
done

for f in logs/*.log; do
    echo "${f##*/}"        # strip the directory: logs/app.log -> app.log
done
```

Globs are sorted and safe with spaces: each file name is one item. If
nothing matches, the loop runs **once** with the literal pattern `*.log`.
`shopt -s nullglob` makes a pattern with no matches expand to nothing.

### Over arguments and arrays

```bash
for arg in "$@"; do echo "[$arg]"; done      # every script argument
for arg; do echo "[$arg]"; done              # same: "in "$@"" is the default

colors=(red green "light blue")
for c in "${colors[@]}"; do echo "$c"; done  # 3 items, "light blue" whole
for i in "${!colors[@]}"; do                 # the indexes: 0 1 2
    echo "$i: ${colors[i]}"
done
```

**Always quote** `"$@"` and `"${arr[@]}"`. Without quotes, bash splits items
at spaces: `light blue` would become two items.

### Over command output (careful)

```bash
for user in $(cut -d: -f1 /etc/passwd); do echo "$user"; done
```

`$(...)` is split at **every space, tab and newline**, and globs in the
output are expanded. Fine for simple words like user names, wrong for lines
that may contain spaces. Read lines with `while read` instead (section 3).

## 2. C-style `for`

```bash
for ((i = 0; i < 10; i++)); do echo "$i"; done
for ((i = 10; i > 0; i -= 3)); do echo "$i"; done     # 10 7 4 1
for ((i = 0, j = 10; i < j; i++, j--)); do echo "$i $j"; done
```

Inside `(( ))` you write arithmetic like in C: no `$` before variables,
`<`, `>=`, `==`, `%`, `+=`, `++` all work.

## 3. `while` and `until`

```bash
n=1
while (( n <= 5 )); do       # run while the condition is TRUE
    echo "$n"
    ((n++))
done

n=1
until (( n > 5 )); do        # run while the condition is FALSE
    echo "$n"
    ((n++))
done
```

The condition is any **command**: the loop goes on while it exits with 0.

```bash
while ! ping -c1 -W1 db-01 &>/dev/null; do    # wait for a host to come up
    sleep 2
done

until [[ -f /tmp/ready ]]; do sleep 1; done   # wait for a file

while true; do ... ; done                     # forever (until break or Ctrl+C)
while :; do ... ; done                        # same, ":" is a no-op that succeeds
```

### Reading a file line by line

This is **the** way to process lines in bash:

```bash
while IFS= read -r line; do
    echo "got: $line"
done < servers.txt
```

- `read` reads one line into `line` and fails at end of file, which ends the loop.
- `IFS=` keeps leading and trailing spaces.
- `-r` keeps backslashes as they are.
- `< servers.txt` goes **after** `done`: it feeds the whole loop.

Split each line into fields with `IFS`:

```bash
while IFS=: read -r user _ uid _; do       # _ = "don't care" fields
    echo "$user has uid $uid"
done < /etc/passwd

while IFS=, read -r name count; do          # CSV
    echo "$name: $count"
done < <(tail -n +2 inventory.csv)          # skip the header line
```

The last field gets **the rest of the line**, so `read -r a b` on
`x y z` gives `a=x`, `b="y z"`.

If the last line has no newline, `read` returns failure but still fills
`line`. `while IFS= read -r line || [[ -n $line ]]` handles that.

### Pipe vs process substitution

```bash
count=0
grep -v '^#' conf | while read -r line; do ((count++)); done
echo "$count"     # 0 !  the loop ran in a subshell (right side of a pipe)

count=0
while read -r line; do ((count++)); done < <(grep -v '^#' conf)
echo "$count"     # right: the loop ran in the current shell
```

## 4. `break` and `continue`

```bash
for i in {1..10}; do
    (( i == 3 )) && continue    # skip the rest of THIS round, go to the next
    (( i == 7 )) && break       # leave the loop entirely
    echo "$i"                   # 1 2 4 5 6
done
```

In nested loops, `break 2` / `continue 2` act on the loop **two levels** up:

```bash
for host in web-01 web-02; do
    for port in 22 80 443; do
        [[ $port == 80 ]] && continue 2   # next host
        echo "$host:$port"
    done
done
```

## 5. Nested loops

```bash
for i in {1..3}; do
    for j in {1..3}; do
        printf '%3d' $((i * j))
    done
    echo                       # newline after each row
done
```

## 6. Useful patterns

```bash
# Count things
n=0; for f in *.log; do ((n++)); done; echo "$n log files"

# Retry a command up to 5 times
for try in {1..5}; do
    curl -fs http://localhost/health && break
    echo "try $try failed"; sleep 1
done

# Rename *.txt to *.bak
for f in *.txt; do mv -- "$f" "${f%.txt}.bak"; done

# key=value config
while IFS='=' read -r key value; do
    [[ -z $key || $key == \#* ]] && continue   # skip blanks and comments
    echo "$key -> $value"
done < app.conf

# One-liner form: the same loop on one line, separated by ;
for f in *.log; do gzip "$f"; done
```

## Cheat sheet

| Loop | Use it for |
|------|-----------|
| `for x in a b c` | a fixed list |
| `for i in {1..10}` | a fixed range |
| `for f in *.log` | files |
| `for a in "$@"` | script arguments |
| `for x in "${arr[@]}"` | array items |
| `for ((i=0; i<n; i++))` | counting with variables |
| `while cond` / `until cond` | repeat while / until a condition |
| `while IFS= read -r line; do ...; done < file` | lines of a file |
| `break` / `continue` (`N`) | leave / skip (N levels up) |

See also: `help for`, `help while`, `help read`.
