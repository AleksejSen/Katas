# Learn: finding what fills the disk

"Disk full" is one of the most common production incidents. Logs grow,
backups pile up, someone copies a VM image into their home directory. Work
from the top down: **which filesystem → which directory → which files**.

---

## 1. `df`: how full is each filesystem?

```bash
df -h                  # all filesystems, human-readable sizes
df -h /srv/data        # the filesystem that holds this path
df -hT                 # also show the filesystem type (ext4, xfs, overlay, tmpfs...)
df -i                  # inodes: you can run out of "file slots" before bytes!
```

```
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1        50G   46G  4.0G  92% /
```

`df` asks the filesystem itself, so it's fast and always right about *how
full* the disk is. It can't tell you *what* is using the space.

## 2. `du`: how much space do directories use?

```bash
du -sh /srv/data                 # one total for the directory (-s = summary)
du -sh /srv/data/*               # one total per entry (skips hidden ones!)
du -h --max-depth=1 /srv/data    # per subdirectory, includes hidden ones
du -h -d 1 /srv/data             # short form of --max-depth
du -ah /srv/data                 # every file and directory (-a = all)
du -xh -d1 /                     # -x: stay on this filesystem (skip /proc, mounts)
du -sh --apparent-size file      # logical size instead of disk blocks
du -cb *.log | tail -1           # -c adds a grand total, -b = bytes
```

### Sort the output

```bash
du -h -d1 /srv/data | sort -rh         # -h understands K, M, G; -r = biggest first
du -s /srv/data/*/ | sort -rn | head   # plain numbers (KiB) → sort -n works
```

`sort -h` sorts "human" numbers (`2G` > `900M`). `sort -n` only works on plain
numbers. Mixing them up gives nonsense order, e.g. `9M` above `1G`.

### The classic drill-down

```bash
sudo du -xh -d1 / 2>/dev/null | sort -rh | head      # which top-level dir?
sudo du -xh -d1 /var 2>/dev/null | sort -rh | head   # go one level deeper...
sudo du -xh -d1 /var/log 2>/dev/null | sort -rh | head
```

`2>/dev/null` hides "Permission denied" noise.

**Interactive alternative:** `ncdu /srv/data`. Arrow keys to browse, `d` to
delete, `q` to quit. Installed in this lab.

---

## 3. `find`: search files by size, age, name, type

`find` walks the directory tree and tests every entry. Its general form is
`find WHERE TESTS ACTIONS`.

### By size

```bash
find /srv/data -type f -size +100M        # bigger than 100 MiB
find /srv/data -type f -size +10M -size -50M   # between 10 and 50 MiB
find /srv/data -type f -size 0            # empty files (or -empty)
find /var/log -type f -size +1G -ls       # -ls prints details like ls -l
```

Units: `c` bytes, `k` KiB, `M` MiB, `G` GiB.
Gotcha: `find` **rounds sizes up** to the unit. A 1-byte file has `-size 1M`.
Use `c` (bytes) when you need exact boundaries.

### By age

| Test | Meaning |
|------|---------|
| `-mtime +7` | modified **more than** 7 days ago |
| `-mtime -7` | modified **less than** 7 days ago |
| `-mtime 7`  | exactly 7 (between 7 and 8 days) ago |
| `-mmin -30` | modified in the last 30 minutes |
| `-newer ref` | modified after file `ref` |
| `-atime` / `-ctime` | access time / inode change time |

### By name and type

```bash
find /srv/data -name '*.tmp'          # quote the pattern so the shell doesn't expand it
find /srv/data -iname '*.JPG'         # case-insensitive
find /srv/data -type d -name cache    # directories only (f = file, l = link)
find /srv/data -type d -empty         # empty directories
find /srv/data -maxdepth 1            # don't descend deeper than 1 level
find /srv/data -mindepth 1            # skip the starting directory itself
find /srv/data -path '*/cache/*'      # match against the whole path
find /srv/data -name '*.log' -o -name '*.tmp'     # OR
find /srv/data ! -name '*.log'        # NOT
```

### Custom output with `-printf`

```bash
find /srv/data -type f -printf '%s %p\n'     # size in bytes + path
find /srv/data -type f -printf '%k KiB %p\n' # size in KiB
find /srv/data -type f -printf '%TY-%Tm-%Td %p\n'  # modification date + path
```

| Code | Meaning |
|------|---------|
| `%p` | path | 
| `%f` | file name only |
| `%s` | size in bytes |
| `%k` | disk usage in KiB |
| `%u` / `%g` | owner / group |
| `%m` | octal permissions |
| `%T@` | mtime as a Unix timestamp |

---

## 4. Top N largest files: the classic pipeline

```bash
find /srv/data -type f -printf '%s %p\n' | sort -rn | head -5
```

Step by step:

1. `find ... -printf '%s %p\n'` → `61440000 /srv/data/backups/db/prod.sql`
2. `sort -rn` → numeric (`-n`), largest first (`-r`)
3. `head -5` → keep the first 5 lines

Only the paths:

```bash
find /srv/data -type f -printf '%s %p\n' | sort -rn | head -5 | cut -d' ' -f2-
```

`cut -d' ' -f2-` = split on spaces, print field 2 **to the end**. File names
that contain spaces survive.

Human-readable sizes:

```bash
find /srv/data -type f -printf '%s %p\n' | sort -rn | head -5 | numfmt --to=iec --field=1
find /srv/data -type f -exec du -h {} + | sort -rh | head -5
ls -lhS /srv/data/backups/db     # one directory, sorted by size (-S)
```

---

## 5. Summing sizes with `awk`

```bash
find /srv/data -name '*.log' -printf '%s\n' | awk '{s += $1} END {print s}'
#   bytes →  MiB:   print s/1024/1024
#   whole MiB:      print int(s/1048576)
find /srv/data -name '*.log' -printf '%s\n' | paste -sd+ | bc     # alternative
```

`awk` runs `{s += $1}` on each line, then `END {...}` once at the end.

---

## 6. Deleting safely

**Always preview first.** Run the same `find` without the action, read the
list, then add `-delete`.

```bash
find /srv/data -name '*.tmp' -mtime +7              # 1. look
find /srv/data -name '*.tmp' -mtime +7 | wc -l      # 2. count
find /srv/data -name '*.tmp' -mtime +7 -delete      # 3. delete
```

Other ways to act on the results:

```bash
find ... -exec rm -v {} +            # rm many files per call, verbose
find ... -exec rm -i {} \;           # ask for each file
find ... -print0 | xargs -0 rm -v    # -print0/-0 handle spaces and newlines in names
find /srv/data/cache -type d -empty -delete    # remove empty dirs, deepest first
```

⚠ The **order matters**: `find / -delete -name '*.tmp'` deletes *everything*,
because `-delete` runs before the name test. Put `-delete` last.

⚠ `rm -rf $DIR/` with an empty `$DIR` becomes `rm -rf /`. Quote variables and
use `${DIR:?}` in scripts.

### Deleted but still not free?

If `df` doesn't drop after deleting a big file, a process still has it open.
See challenge 07 (`lsof +L1`).

### Don't delete active logs, empty them

```bash
truncate -s 0 /var/log/app/huge.log     # empty it, the writer keeps working
: > /var/log/app/huge.log               # same thing
journalctl --vacuum-size=200M           # shrink the systemd journal
```

---

## 7. Cheat sheet

| Goal | Command |
|------|---------|
| how full is the disk | `df -h` |
| inodes | `df -i` |
| biggest directories | `du -h -d1 DIR \| sort -rh \| head` |
| biggest files | `find DIR -type f -printf '%s %p\n' \| sort -rn \| head` |
| files over 100 MB | `find DIR -type f -size +100M -ls` |
| older than 30 days | `find DIR -mtime +30` |
| sum of sizes | `... -printf '%s\n' \| awk '{s+=$1} END {print s}'` |
| delete old tmp | `find DIR -name '*.tmp' -mtime +7 -delete` |
| empty dirs | `find DIR -type d -empty -delete` |
| interactive | `ncdu DIR` |
