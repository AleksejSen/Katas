# Learn: pipes and redirection

Every process starts with three open **file descriptors** (FDs):

| FD | Name | Default |
|----|------|---------|
| 0 | **stdin** | keyboard |
| 1 | **stdout** | terminal: normal output |
| 2 | **stderr** | terminal: errors and diagnostics |

Redirection changes where they point **before** the command runs. The command
itself doesn't know or care.

---

## 1. Output redirection

```bash
cmd > file          # stdout to file (create or TRUNCATE)
cmd >> file         # stdout, append
cmd 2> file         # stderr to file
cmd 2>> file        # stderr, append
cmd > out 2> err    # each to its own file
cmd > file 2>&1     # both into the same file ("2 goes where 1 goes")
cmd &> file         # same, bash shorthand
cmd &>> file        # both, append
cmd > /dev/null     # discard stdout
cmd 2> /dev/null    # discard errors ("silence the noise")
cmd &> /dev/null    # discard everything (only the exit code matters)
```

`/dev/null` is a black hole: writes vanish, reads return EOF.

### Order matters

Redirections are processed **left to right**. `2>&1` means "make FD 2 a
copy of what FD 1 is **right now**".

```bash
cmd > file 2>&1     # 1 -> file, then 2 -> (where 1 is) file   => both in file
cmd 2>&1 > file     # 2 -> terminal (where 1 is now), then 1 -> file
                    #   => errors on screen, output in file
cmd 2>&1 >/dev/null | wc -l   # count ONLY stderr: 2 -> pipe, then 1 -> null
```

The last line is a well-known trick: it sends stderr into the pipe and
discards stdout.

## 2. Input redirection

```bash
cmd < file              # stdin from a file
wc -l < file            # wc doesn't see a name, prints only the number
mysql db < dump.sql
cmd << 'EOF'            # here-document: stdin is the following lines
line 1
line 2
EOF
cmd <<< "some text"     # here-string: stdin is one string (+ newline)
bc <<< '3*7'            # 21
read -r a b <<< "x y"   # split a string into variables
```

### Here-documents

```bash
cat > banner.txt << EOF       # unquoted delimiter: $VARS and $(cmds) EXPAND
Hello $USER, today is $(date +%A)
EOF

cat > banner.txt << 'EOF'     # quoted delimiter: everything LITERAL
Use $HOME and $(pwd) as written
EOF

cat <<- EOF                   # <<- strips leading TABs (indent in scripts)
	indented with tabs
	EOF
```

## 3. Pipes `|`

`a | b` connects stdout of `a` to stdin of `b`. Both run **at the same time**
and data streams through. That is why `big-command | head -1` returns
instantly: when `head` exits, `big-command` gets SIGPIPE.

```bash
ps aux | grep nginx
cat access.log | cut -d' ' -f1 | sort | uniq -c | sort -rn | head
cmd |& less           # stdout AND stderr into the pipe (= 2>&1 |)
```

Only **stdout** goes through a pipe. Errors still appear on the screen,
which is often what you want.

### Exit status of a pipeline

```bash
grep nomatch /etc/passwd | sort; echo $?     # 0: status of the LAST command (sort)
echo "${PIPESTATUS[@]}"                       # 1 0: every command's status (right after)
set -o pipefail                               # status = last NON-ZERO status in the pipe
grep nomatch /etc/passwd | sort; echo $?     # 1
```

Put `set -euo pipefail` at the top of scripts, so a failure in the middle
of a pipeline is not silently ignored.

## 4. `tee`: a T-junction

`tee` copies stdin to stdout **and** to files.

```bash
cmd | tee out.txt               # see it AND save it
cmd | tee -a log.txt            # append instead of overwrite
cmd | tee a.txt b.txt           # several files
cmd | tee out.txt | grep ERR    # save everything, keep processing
cmd | tee -a log > copy.txt     # append to log, overwrite copy, nothing on screen
cmd 2>&1 | tee build.log        # log a build including errors
```

### Writing root-owned files: `sudo tee`

```bash
sudo echo "x=1" >> /etc/app.conf        # FAILS: Permission denied
```

The **redirection** (`>>`) is done by **your** shell before `sudo` runs,
and your shell is not root. Only `echo` runs as root. The fix is to run
something that writes the file *as root*:

```bash
echo "x=1" | sudo tee -a /etc/app.conf          # append as root
echo "x=1" | sudo tee -a /etc/app.conf >/dev/null   # ... quietly
sudo sh -c 'echo "x=1" >> /etc/app.conf'        # alternative
```

## 5. `xargs`: turn lines into arguments

Many commands (`rm`, `cp`, `chmod`, `kill`) take **arguments**, not stdin.
`xargs` reads stdin and builds command lines from it.

```bash
cat list | xargs rm                 # rm file1 file2 file3 ...
cat list | xargs -n 1 echo          # one argument per command
cat list | xargs -I{} cp {} /backup/   # place the argument anywhere
cat list | xargs -t rm              # print each command before running it
cat list | xargs -p rm              # ask before each
cat list | xargs -r rm              # don't run at all if the input is empty
cat list | xargs -P 4 -n 1 gzip     # 4 in parallel
pgrep -u bob | xargs kill
```

### Spaces in names

By default xargs splits on **any whitespace** and treats quotes specially, so
`my file.txt` becomes `my` and `file.txt`. Fixes:

```bash
xargs -d '\n' rm < list           # split on newlines only (GNU)
tr '\n' '\0' < list | xargs -0 rm # NUL-separated: the bulletproof way
find . -name '*.tmp' -print0 | xargs -0 rm   # find + xargs, always use -print0/-0
```

## 6. Substitution

```bash
echo "Today is $(date +%F)"         # command substitution: output as text
files=$(ls | wc -l)
diff <(ls dirA) <(ls dirB)          # process substitution: output as a FILE NAME
comm -3 <(sort a) <(sort b)
while read -r line; do ...; done < <(cmd)   # loop over output in this shell
cmd > >(tee log)                    # write to a process
```

`<(cmd)` becomes something like `/dev/fd/63`, a file the other command can
open and read. Use it with commands that want **file names** (`diff`,
`comm`, `join`, `paste`).

## 7. Grouping

```bash
{ echo header; cat data; } > report.txt     # one redirection for several commands
( cd /tmp && tar czf x.tgz dir )            # subshell: the cd doesn't affect you
{ cmd1; cmd2; } 2>&1 | tee log
```

## 8. Advanced FDs (good to recognise)

```bash
exec > >(tee -a script.log) 2>&1   # in a script: log everything from here on
exec 3> file; echo hi >&3; exec 3>&-   # open FD 3, write to it, close it
mkfifo /tmp/pipe                   # a named pipe: a pipe with a name in the filesystem
```

## Cheat sheet

**Output**

| Command | Does |
|---|---|
| `> f` / `>> f` | stdout to f: overwrite / append |
| `2> f` / `2>> f` | stderr to f |
| `&> f` | both to f |
| `> f 2>&1` | both to f (portable) |
| `2>/dev/null` | discard errors |
| `2>&1 >/dev/null \| wc -l` | pipe only stderr |

**Input**

| Command | Does |
|---|---|
| `< f` | read stdin from f |
| `<< 'EOF'` | here-doc, no expansion |
| `<< EOF` | here-doc, variables expanded |
| `<<< "text"` | here-string |

**Pipes**

| Command | Does |
|---|---|
| `a \| b` | stdout of a to b |
| `a \|& b` | stdout and stderr to b |
| `${PIPESTATUS[@]}` | exit code of each stage |
| `set -o pipefail` | pipe fails if any stage fails |
| `tee f` / `tee -a f` | copy to file and screen |
| `\| sudo tee -a /etc/f >/dev/null` | append to a root-owned file |

**`xargs`**

| Command | Does |
|---|---|
| `xargs -n1` | one argument per command |
| `xargs -I{} cmd {}` | place argument |
| `xargs -t` | print each command |
| `xargs -r` | skip if no input |
| `xargs -P4` | 4 in parallel |
| `find -print0 \| xargs -0` | safe with odd file names |
| `xargs -d '\n'` | split on lines only |

**Grouping and substitution**

| Command | Does |
|---|---|
| `$(cmd)` | output as text |
| `<(cmd)` | output as a file |
| `{ a; b; } > f` | group, same shell |
| `( a; b )` | group in a subshell |
