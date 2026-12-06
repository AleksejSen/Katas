# Learn: working with files

---

## 1. Creating files and directories

```bash
touch file.txt                 # create an empty file (or update its timestamp)
touch a.txt b.txt c.txt        # several at once
touch log{1..5}.txt            # brace expansion: log1.txt ... log5.txt
touch -d '2024-01-01 12:00' f  # set a specific modification time
mkdir dir                      # one directory
mkdir -p a/b/c                 # with parents, no error if it exists
mkdir -p app/{bin,etc,log}     # three directories in app/
```

### Brace expansion vs globbing

**Brace expansion** builds words from a pattern, whether files exist or not:

```bash
echo file{1..3}.txt        # file1.txt file2.txt file3.txt
echo {a,b,c}-dir           # a-dir b-dir c-dir
echo {01..10}              # zero-padded: 01 02 ... 10
echo {a..e}                # a b c d e
cp config.yml{,.bak}       # cp config.yml config.yml.bak  (backup trick)
mv report.{txt,md}         # mv report.txt report.md
```

**Globbing** matches names of files that **exist**:

| Pattern | Matches |
|---------|---------|
| `*` | any characters (not a leading `.`) |
| `?` | exactly one character |
| `[abc]` | one of a, b, c |
| `[0-9]` | one digit |
| `[!0-9]` | one character that is not a digit |
| `**` | any depth of directories (after `shopt -s globstar`) |

```bash
ls *.jpg                 # all jpg files
ls report-2024-0?.txt    # report-2024-01.txt ... -09
ls [A-Z]*                # names starting with a capital letter
echo *                   # quick way to see what a glob expands to
```

If nothing matches, bash passes the pattern on unchanged, and the command
complains `No such file`. `shopt -s nullglob` makes it expand to nothing.

## 2. Writing content

```bash
echo "Hello" > file.txt         # create/overwrite with one line
echo "more"  >> file.txt        # append a line
printf 'line1\nline2\n' > f     # several lines, exact control (\n, \t)
echo -e 'a\nb' > f              # echo -e interprets \n too
cat > f                          # type lines, finish with Ctrl+D
cat > config.ini <<'EOF'         # here-document: multi-line text in a script
[server]
port = 8080
EOF
cat file.txt                     # show it
```

`>` **truncates** the file first. One wrong `>` instead of `>>` and the
content is gone. `set -o noclobber` makes `>` refuse to overwrite. `>|`
overrides that.

## 3. Copying: `cp`

```bash
cp src.txt dst.txt              # copy a file (overwrites dst silently!)
cp a.txt b.txt dir/             # several files into a directory
cp *.jpg photos/                # with a glob
cp -r dir/ copy/                # a directory, recursively
cp -a dir/ backup/              # archive: recursive + keep permissions, owner,
                                # timestamps, symlinks. Use this for backups
cp -p f g                       # keep mode, owner, timestamps (not recursive)
cp -i src dst                   # ask before overwriting
cp -n src dst                   # never overwrite
cp -u src dst                   # only if src is newer than dst
cp -v ...                       # verbose: print what it does
cp --backup=numbered f g        # keep the old g as g.~1~
cp -l f g                       # make a hard link instead of copying
```

Trailing slash rule: `cp -r dir copy` creates `copy` if it does not exist.
If `copy` already exists, it creates `copy/dir`. Check with `ls` afterwards.

## 4. Moving and renaming: `mv`

A rename is just a move inside the same directory.

```bash
mv old.txt new.txt          # rename
mv file.txt dir/            # move into a directory
mv *.log logs/              # move many
mv dir1 dir2                # rename a directory (if dir2 doesn't exist)
mv -i src dst               # ask before overwriting
mv -n src dst               # never overwrite
mv -v ...                   # verbose
```

Within one filesystem, `mv` is instant: only the name changes, the data
stays where it is. Across filesystems it copies and then deletes.

### Renaming many files

There is no built-in "mass rename". Use a loop with parameter expansion:

```bash
for f in *.txt; do mv -- "$f" "${f%.txt}.bak"; done      # change extension
for f in *\ *;  do mv -- "$f" "${f// /_}"; done          # spaces -> underscores
for f in IMG_*; do mv -- "$f" "photo_${f#IMG_}"; done    # change prefix
```

`${f%.txt}` removes `.txt` from the end. `${f#IMG_}` removes `IMG_` from
the start. `${f// /_}` replaces every space with `_`.

## 5. Deleting: `rm`, `rmdir`

```bash
rm file.txt             # delete a file. There is NO trash can
rm -i *.txt             # ask for each file
rm -I *                 # ask once if more than 3 files
rm -r dir/              # delete a directory and its content
rm -rf dir/             # ... and never ask, ignore missing files
rmdir dir/              # delete an empty directory only (safe)
rm -v ...               # print each deleted file
```

⚠ Before any `rm` with a glob, run `ls` with the same glob first to see
what it matches. Never write `rm -rf $DIR/` in scripts without checking
that `$DIR` is set (`${DIR:?}`): if it is empty, the command becomes `rm -rf /`.

## 6. Awkward file names

```bash
ls "my file.txt"       # quotes keep spaces together
ls my\ file.txt        # or escape the space
rm -- -dangerous       # -- means "end of options": what follows is a name
rm ./-dangerous        # or give a path that does not start with -
ls -b                  # show escapes for odd characters
```

Tab completion inserts the escapes for you.

## 7. Links: `ln`

Every file is an **inode** (the data plus metadata: owner, mode, size,
timestamps). A directory entry is just a **name** that points to an inode.

```bash
ln original.txt hard.txt        # hard link: a second name for the SAME inode
ln -s original.txt soft.txt     # symbolic link: a small file holding a path
ln -s /opt/app-2.1 /opt/app     # typical use: a stable path to a versioned dir
ln -sfn /opt/app-2.2 /opt/app   # re-point an existing symlink (-f force, -n no-deref)
ls -li                          # -i shows inode numbers: hard links share one
readlink soft.txt               # the stored target path
```

| | Hard link | Symbolic link |
|---|-----------|---------------|
| Points to | the inode | a path (text) |
| Original deleted | data survives (still has a name) | link breaks (dangling) |
| Across filesystems | no | yes |
| To directories | no | yes |
| `ls -l` | looks like a normal file, link count > 1 | `l` type, `name -> target` |

The second column of `ls -l` is the hard-link count. The data is freed only
when that count reaches 0 and no process has the file open.

## 8. Inspecting files

```bash
file report.pdf         # guess the type from the content: "PDF document"
file -b /dev/null       # -b: brief, no file name
stat file.txt           # inode, size, blocks, mode, owner, all timestamps
stat -c '%n %s %a %U' f # custom format: name size octal-mode owner
stat -c %h f            # number of hard links
stat -c %F f            # file type in words ("regular file", "directory"...)
ls -l f                 # first character: - d l c b s p
wc -c f                 # size in bytes
du -h f                 # disk space used
```

The three timestamps: **mtime** (content changed), **ctime** (metadata
changed: permissions, owner, rename) and **atime** (last read).

## 9. Basic permissions (more in challenge 02)

```bash
chmod +x script.sh      # make executable for everyone (respecting umask)
chmod u+x script.sh     # only the owner
chmod 755 script.sh     # rwxr-xr-x
chmod 700 script.sh     # rwx------: only the owner
chmod 644 file.txt      # rw-r--r--
./script.sh             # run a script in the current directory
sudo chown alice file   # change the owner
sudo chown alice:devs f # owner and group (chgrp devs f: only the group)
sudo chown "$USER": f   # give a root-owned file back to yourself (and your group)
sudo chown -R alice dir # recursively
```

| Octal | Bits | Meaning |
|-------|------|---------|
| 7 | rwx | read, write, execute |
| 6 | rw- | read, write |
| 5 | r-x | read, execute |
| 4 | r-- | read only |
| 0 | --- | nothing |

The three digits are **owner, group, others**.

## Cheat sheet

**Create and write**

| Command | Does |
|---------|------|
| `touch f` | create empty file |
| `mkdir -p a/b/c` | create dirs with parents |
| `echo x > f` | overwrite f |
| `echo x >> f` | append to f |
| `printf 'a\nb\n' > f` | write several lines |
| `cat > f <<'EOF'` ... `EOF` | here-document |

**Copy, move, delete**

| Command | Does |
|---------|------|
| `cp a b` | copy file |
| `cp -r dir copy` | copy directory |
| `cp -a dir backup` | copy, keep everything (backups) |
| `cp -i` / `-n` / `-u` | ask / never / only if newer |
| `mv a b` | move or rename |
| `rm f` | delete file (no trash) |
| `rm -r dir` | delete directory |
| `rmdir dir` | delete empty directory |
| `rm -- -name` or `rm ./-name` | name starting with `-` |

**Links**

| Command | Does |
|---------|------|
| `ln f hard` | hard link (same inode) |
| `ln -s f soft` | symlink (stores a path) |
| `ln -sfn new link` | re-point a symlink |
| `readlink link` | show symlink target |
| `ls -li` | show inode numbers |

**Inspect and permissions**

| Command | Does |
|---------|------|
| `file f` | type from content |
| `stat f` | all metadata |
| `stat -c '%h %i %F %a' f` | links, inode, type, mode |
| `chmod u+x f` | owner may execute |
| `chmod 755` / `644` / `700` | `rwxr-xr-x` / `rw-r--r--` / `rwx------` |
| `sudo chown user:group f` | change owner and group |

**Patterns**

| Pattern | Gives |
|---------|-------|
| `f{1..3}` | `f1 f2 f3` |
| `{a,b}-x` | `a-x b-x` |
| `cp f{,.bak}` | `cp f f.bak` |
| `*` `?` `[a-z]` `[!x]` | glob: any, one char, range, not x |
| `${f%.txt}` | strip `.txt` from end |
| `${f#IMG_}` | strip `IMG_` from start |
| `${f// /_}` | replace all spaces with `_` |
