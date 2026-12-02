# Learn: the basics a script is made of

A bash script is just commands you could type, saved in a file. This guide
covers the everyday ones: moving around, making and changing files,
permissions, globs, and chaining commands.

---

## 1. Where am I, what is here

```bash
pwd                 # print working directory: /home/student/practice/e01
ls                  # list names
ls -l               # long: permissions, owner, size, date
ls -la              # include hidden files (names starting with .)
ls -A               # hidden too, but not . and ..
ls -lh              # human sizes: 4.0K, 12M
ls -ltr             # sort by time, newest last
cd dir              # change directory
cd ..               # one up
cd                  # home (~)
cd -                # back to the previous directory
```

**Absolute** paths start with `/` (`/etc/hosts`); **relative** paths start
from where you are (`project/logs`). `~` is your home, `.` is here, `..` is
the parent.

## 2. Making things

```bash
mkdir logs                  # one directory
mkdir -p a/b/c              # with parents; no error if it exists
mkdir -p proj/{src,docs}    # brace expansion: proj/src proj/docs
touch file.txt              # empty file (or update its time)
touch log{1..5}.txt         # log1.txt ... log5.txt
echo 'hi' > file.txt        # create/overwrite with content
echo 'more' >> file.txt     # append
cat > notes.txt <<'EOF'     # several lines (here-document)
line one
line two
EOF
```

**Brace expansion** writes out words before the command runs:
`echo {a,b}{1,2}` prints `a1 a2 b1 b2`; `{01..10}` keeps the zero padding.

## 3. Copy, move, delete, link

```bash
cp src dst                 # copy a file
cp -r dir1 dir2            # copy a directory tree
cp -a dir1 dir2            # archive: keep permissions, times, links
mv old new                 # rename
mv file dir/               # move into a directory
rm file                    # delete (no undo, no trash!)
rm -r dir                  # delete a directory tree
rm -i *.log                # ask before each file
rmdir empty_dir            # only if empty
ln -s target linkname      # symbolic link (a pointer to a path)
ln target linkname         # hard link (another name for the same file)
readlink -f linkname       # where does the link really point
```

A relative symlink target is resolved **from the link's directory**, not
from where you ran `ln`.

## 4. Looking at files

```bash
cat file                   # whole file
less file                  # page through it (q quits, / searches)
head -n 5 file             # first 5 lines
tail -n 5 file             # last 5 lines
wc -l file                 # count lines
file thing                 # what kind of file is this
stat file                  # all metadata
```

## 5. Permissions

```
-rwxr-xr--  1 student student 20 Jan 1 12:00 run.sh
│└┬┘└┬┘└┬┘
│ │  │  └── others: r--   read only
│ │  └───── group:  r-x   read + execute
│ └──────── user:   rwx   read + write + execute
└────────── type: - file, d directory, l link
```

Each triple is a number: r=4, w=2, x=1. `rwxr-xr--` = 7 5 4 = `754`.

```bash
chmod u+x run.sh           # add execute for the owner (user)
chmod go-w file            # remove write for group and others
chmod a+r file             # read for all
chmod 644 file             # rw-r--r--   normal file
chmod 755 script.sh        # rwxr-xr-x   script / directory
chmod 600 secret           # rw-------   private
chmod -R u+rwX dir         # recursive; X = execute only on dirs
```

Symbolic (`u+x`) changes only the bits you name; numeric (`600`) sets all
of them. A script needs `x` to run as `./script.sh`; `bash script.sh` works
without it.

## 6. Globs: picking files by pattern

The **shell** expands globs to the matching file names before the command
runs:

| Glob | Matches |
|------|---------|
| `*` | any characters (also none), not a leading `.` |
| `?` | exactly one character |
| `[abc]` | one of a, b, c |
| `[2-4]` | one of 2, 3, 4 |
| `[!0-9]` | one character that is not a digit |

```bash
ls *.txt                   # every .txt file
ls log?.txt                # log1.txt, not log10.txt
ls log[2-4].txt            # log2 log3 log4
rm *.tmp ~*                # files ending in .tmp, or starting with ~
echo *.tmp                 # dry run: see what a glob expands to
shopt -s nullglob          # no match -> nothing (default: the pattern itself)
shopt -s globstar          # ** matches across directories: ls **/*.sh
```

A glob must match the **whole name**: `*.tmp` does not match `a.tmp.bak`.

## 7. Chaining commands

```bash
cmd1 ; cmd2                # run both, one after the other
cmd1 && cmd2               # cmd2 only if cmd1 SUCCEEDED (exit status 0)
cmd1 || cmd2               # cmd2 only if cmd1 FAILED
cmd1 | cmd2                # stdout of cmd1 into stdin of cmd2
mkdir -p build && cd build                # typical
grep -q root /etc/passwd || echo "no root?"
cmd && echo ok || echo failed              # "ok" or "failed"
{ date; whoami; } > info.txt               # group: both outputs into one file
```

Every command returns an **exit status**: 0 means success, anything else
failure. `echo $?` shows the last one.

`a && b || c` is **not** if/else: `c` also runs when `a` succeeds and `b`
fails. Use a real `if` when `b` can fail.

## 8. Command substitution

`$(cmd)` is replaced by the output of `cmd`:

```bash
echo "Today is $(date +%A)"
count=$(ls | wc -l)
echo "I am $(whoami) on $(hostname)"
```

## Cheat sheet

| Task | Command |
|------|---------|
| make a tree | `mkdir -p a/{b,c}` |
| many files | `touch f{1..5}.txt` |
| copy / move / delete | `cp`, `mv`, `rm` (`-r` for directories) |
| symlink | `ln -s target name` |
| owner may execute | `chmod u+x f` |
| private | `chmod 600 f` |
| pattern | `*`, `?`, `[2-4]` |
| on success / failure | `&&` / `\|\|` |
| output as text | `$(cmd)` |

See also: `man ls`, `man chmod`, `help cd`.
