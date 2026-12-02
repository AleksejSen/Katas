# Learn: conditionals

Bash decides with **exit statuses**: every command ends with a number, and
0 means success ("true"), anything else failure ("false"). `if` runs a
command and picks a branch from that number.

---

## 1. if / elif / else

```bash
if grep -q student /etc/passwd; then
    echo "user exists"
elif [[ -f /etc/shadow ]]; then
    echo "no student, but shadow exists"
else
    echo "neither"
fi

if [[ -d /tmp ]]; then echo yes; fi     # one line: ; before then and fi
```

The thing after `if` is **any command**. `[[ ... ]]`, `[ ... ]` and
`(( ... ))` are commands made for testing.

## 2. Which test to use

| Syntax | What it is | Use it for |
|--------|-----------|-----------|
| `[[ ... ]]` | bash keyword | strings, files, patterns, regex (prefer this) |
| `(( ... ))` | bash arithmetic | numbers |
| `[ ... ]` / `test` | POSIX command | scripts that must run in `sh` |

`[[ ]]` is safer: no word splitting inside, so `[[ -f $file ]]` works with
spaces; with `[ ]` you must write `[ -f "$file" ]`.

## 3. Strings

```bash
[[ $a == "$b" ]]        # equal  (quote the right side: otherwise a pattern)
[[ $a != "$b" ]]        # not equal
[[ -z $a ]]             # empty (zero length)
[[ -n $a ]]             # not empty
[[ $a < $b ]]           # sorts before (text order!)
[[ $f == *.log ]]       # glob pattern (right side NOT quoted)
[[ $f == @(*.jpg|*.png) ]]   # extended pattern: one of several
```

### Regular expressions

```bash
if [[ $date =~ ^([0-9]{4})-([0-9]{2})-([0-9]{2})$ ]]; then
    echo "year ${BASH_REMATCH[1]}, month ${BASH_REMATCH[2]}"
fi
re='^[a-z_][a-z0-9_-]*$'     # long regexes: put them in a variable
[[ $user =~ $re ]] && echo "valid user name"
```

Do not quote the regex: `[[ $x =~ "a.c" ]]` matches the literal text `a.c`.

## 4. Numbers

```bash
(( a > b ))   (( a >= b ))   (( a == b ))   (( a != b ))
(( a % 2 == 0 ))             # even
(( a >= 10 && a <= 20 ))     # range
(( count ))                  # true when count is not 0
[[ $a -gt $b ]]              # the same with test operators:
                             # -eq -ne -lt -le -gt -ge
```

**Trap:** `[[ 10 > 9 ]]` is false: `>` inside `[[ ]]` compares text.
Numbers go in `(( ))` or use `-gt`.

## 5. Files

| Test | True if the path ... |
|------|----------------------|
| `-e` | exists (any type) |
| `-f` | is a regular file |
| `-d` | is a directory |
| `-L` | is a symbolic link |
| `-s` | exists and is not empty |
| `-r` / `-w` / `-x` | is readable / writable / executable by you |
| `-c` / `-b` / `-p` / `-S` | char device / block device / pipe / socket |
| `a -nt b` / `a -ot b` | a is newer / older than b |

`-f`, `-d`, `-r` and friends **follow symlinks**: a link to a file passes
`-f`. Test `-L` first when links matter.

Root passes `-r` and `-w` on almost everything, whatever the permissions say.

## 6. Combining

```bash
[[ -f $f && -r $f ]]          # AND
[[ $x == a || $x == b ]]      # OR
[[ ! -d $dir ]]               # NOT
if ! mkdir "$d" 2>/dev/null; then echo "cannot create $d"; fi
cmd1 && cmd2                  # short form: cmd2 if cmd1 succeeded
[[ -d $d ]] || mkdir -p "$d"  # "make sure it exists"
```

## 7. case: one value, many patterns

```bash
case $answer in
    y|Y|yes)      echo "Yes" ;;
    n|N|no)       echo "No" ;;
    [0-9]*)       echo "starts with a digit" ;;
    *.tar.gz|*.tgz) echo "tarball" ;;
    "")           echo "empty" ;;
    *)            echo "anything else" ;;    # default
esac

case ${1,,} in        # lowercase first: matches yes, YES, Yes ...
    yes|y) ... ;;
esac
```

Each branch ends with `;;`. Patterns are globs, tried top to bottom; the
first match wins. `case` is the tidy way to handle options and file types.

## 8. Exit statuses of your own

```bash
[[ -n $1 ]] || { echo "usage: $0 NAME" >&2; exit 1; }
exit 0          # success
exit 2          # e.g. "bad input"
return 1        # inside a function
```

`true` always succeeds, `false` always fails, and `$?` holds the last status.

## Cheat sheet

| Check | Write |
|-------|-------|
| strings equal | `[[ $a == "$b" ]]` |
| empty / not empty | `[[ -z $a ]]` / `[[ -n $a ]]` |
| pattern / regex | `[[ $f == *.sh ]]` / `[[ $s =~ ^[0-9]+$ ]]` |
| number compare | `(( a > b ))` |
| file / dir / link | `-f` / `-d` / `-L` |
| readable / writable | `-r` / `-w` |
| and / or / not | `&&` / `\|\|` / `!` |
| many choices | `case $x in a) ;; *) ;; esac` |

See also: `help [[`, `help test`, `help case`.
