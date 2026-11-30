# Learn: find (and friends)

`find` walks a directory tree and tests every file against your
conditions. Then it prints the matches or runs commands on them. It's the
admin's Swiss-army knife for disk cleanups, audits and bulk changes.

```bash
find [where] [tests...] [action]
find /var/log -name '*.gz' -mtime +30 -delete
```

With no action, it **prints** the matching paths.

---

## 1. By name

```bash
find . -name '*.log'          # exact pattern, case-sensitive (quote it!)
find . -iname 'readme*'       # case-insensitive
find . -name 'app.conf'       # exact name
find . -path '*/cache/*'      # match against the whole path
find . -regex '.*/[0-9]+\.txt'   # regex on the whole path
find . -not -name '*.log'     # negation (also: ! -name)
```

**Quote the pattern.** Without quotes the shell expands `*.log` in the
current directory first, and find gets the wrong arguments.

## 2. By type

| Test | Type |
|------|------|
| `-type f` | regular file |
| `-type d` | directory |
| `-type l` | symbolic link |
| `-type s` / `p` / `c` / `b` | socket / named pipe / char device / block device |
| `-xtype l` | symlink whose target does not exist (**broken link**) |
| `-empty` | empty file or empty directory |

```bash
find . -type d -name cache
find . -type f -empty
find . -empty                     # both empty files and dirs
find /etc -xtype l                # broken symlinks
```

## 3. By size

```bash
find . -size +1M          # more than 1 MiB
find . -size -10k         # less than 10 KiB
find . -size +100M -size -1G   # between
find . -size 0            # exactly 0 bytes
```

Units: `c` bytes, `k` KiB, `M` MiB, `G` GiB. find **rounds up** to whole
units: `-size -1M` only matches empty files, because a 1-byte file counts
as 1M. For exact limits use bytes: `-size -1048576c`.

## 4. By time

| Test | Meaning |
|------|---------|
| `-mtime +30` | content modified **more than** 30 days ago |
| `-mtime -2` | modified **less than** 2 days ago |
| `-mtime 0` | modified in the last 24 hours |
| `-mmin -15` | modified in the last 15 minutes |
| `-atime` / `-amin` | access time |
| `-ctime` / `-cmin` | status change (permissions, owner, rename) |
| `-newer ref` | modified more recently than file `ref` |
| `-newermt '2024-05-01'` | modified after a date |

Days are counted in whole 24-hour periods: `+30` means 31 days or more.

```bash
find /var/log -name '*.gz' -mtime +30        # old rotated logs
find /etc -mmin -60                          # what changed in /etc in the last hour?
find . -newermt '2024-05-01' ! -newermt '2024-05-02'   # changed on May 1st
```

## 5. By owner and permissions

```bash
find . -user alice              # owned by alice
find . -not -user student       # NOT owned by student
find . -group developers
find / -nouser -o -nogroup      # owner/group no longer exists (deleted user)
find . -perm 644                # mode is EXACTLY 644
find . -perm -o+w               # AT LEAST these bits: world-writable (= -perm -002)
find . -perm /u+x,g+x           # ANY of these bits
find / -perm -4000 -type f      # SUID programs (security audit)
find . -type f -perm -o+w       # world-writable files
```

`-perm MODE` = exactly, `-perm -MODE` = all of these bits, `-perm /MODE` =
any of these bits.

## 6. Depth and combining

```bash
find . -maxdepth 1 -type f       # only the top level
find . -mindepth 2               # skip the top level
find . -name '*.tmp' -o -name '*.bak'          # OR
find . \( -name '*.tmp' -o -name '*.bak' \) -mtime +7   # group with \( \)
find . -type d -name .git -prune -o -type f -print     # skip .git directories
find / -xdev -size +500M         # don't cross into other filesystems (/proc, mounts)
```

Tests are joined with **AND** by default. `-o` is OR, `!`/`-not` is NOT.

## 7. Actions

```bash
find . -name '*.bak' -delete               # delete (put it LAST: it acts on what matched before it)
find . -name '*.sh' -exec chmod +x {} +     # run once with many files ({} = the files)
find . -name '*.sh' -exec chmod +x {} \;    # run once PER file (slower)
find . -name '*.conf' -exec grep -l SECRET {} +   # which .conf files contain SECRET
find . -type f -ok rm {} \;                 # ask before each
find . -name '*.log' -print0 | xargs -0 gzip   # safe with spaces in names
find . -type f -ls                          # ls -l style output
find . -type f -printf '%s %p\n'            # custom output
```

`-printf` directives: `%p` path, `%f` name only, `%s` size in bytes,
`%k` KiB, `%m` octal mode, `%u` owner, `%g` group, `%TY-%Tm-%Td` mtime,
`%d` depth, `\n` newline.

⚠ Run the command **without** `-delete` first and read the list. `-delete`
before the tests deletes everything: `find . -delete -name '*.bak'`
wipes the whole tree.

## 8. Recipes

```bash
find . -type f -printf '%s %p\n' | sort -rn | head -5    # 5 biggest files
find . -name '*.log' -printf '%s\n' | awk '{s+=$1} END {print s}'   # total size
find . -name '*.log' -exec du -cb {} + | tail -n1          # same with du
find . -type f | sed 's/.*\.//' | sort | uniq -c | sort -rn   # count files per extension
find /home -type f -size +100M -exec ls -lh {} +             # big files in homes
find /tmp -type f -atime +7 -delete                          # clean /tmp
find . -type f -name '*.py' | xargs wc -l | tail -n1         # lines of Python
find . -type d -empty -delete                                # remove empty directories
```

## 9. Other ways to find things

| Tool | Finds |
|------|-------|
| `locate name` / `plocate` | file names from a prebuilt database (fast, may be outdated; `sudo updatedb`) |
| `which cmd` | the program `cmd` in `$PATH` |
| `type cmd` | what bash runs for `cmd` (alias, builtin, file) |
| `whereis cmd` | binary, source and man page |
| `grep -rl text dir` | files by **content** |
| `fd` | a fast, friendly `find` replacement (if installed) |

## Cheat sheet

**By name and type**

| Test | Matches |
|---|---|
| `find DIR -name '*.x'` | name (quote the glob) |
| `-iname` | ignore case |
| `-path '*/log/*'` | match full path |
| `-regex` | regex on full path |
| `-type f` / `d` / `l` | file / dir / symlink |
| `-xtype l` | broken symlinks |
| `-empty` | empty files or dirs |

**By size and time**

| Test | Matches |
|---|---|
| `-size +1M` / `-10k` / `0` | over 1M / under 10k / empty |
| `-mtime +30` | changed over 30 days ago |
| `-mtime -2` | changed in last 2 days |
| `-mmin -15` | changed in last 15 minutes |
| `-newer f` | newer than f |
| `-newermt '2024-01-01'` | newer than date |

**By owner and permission**

| Test | Matches |
|---|---|
| `-user u` / `-group g` | owner / group |
| `-nouser` | owner no longer exists |
| `-perm 644` | exactly 644 |
| `-perm -o+w` | at least these bits |
| `-perm /u+x` | any of these bits |

**Control**

| Option | Does |
|---|---|
| `-maxdepth N` / `-mindepth N` | limit depth |
| `-o` | or |
| `!` or `-not` | not |
| `\( ... \)` | group |
| `-path ./x -prune -o ...` | skip a directory |
| `-xdev` | stay on this filesystem |

**Actions**

| Action | Does |
|---|---|
| `-print0` | NUL separated, for `xargs -0` |
| `-delete` | delete matches |
| `-exec cmd {} +` | run once with many files |
| `-exec cmd {} \;` | run once per file |
| `-ok cmd {} \;` | ask before each |
| `-ls` | long listing |
| `-printf '%s %p\n'` | custom output: size path |
