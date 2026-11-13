# Learn: when `df` and `du` disagree

Classic on-call puzzle: `df` says the disk is 98% full, but `du` adds up to
much less. Another one: `df -h` shows free space, yet you get
*"No space left on device"*. Both come from how Linux filesystems work.

---

## 1. Files, inodes and links

A file on disk has two parts:

- an **inode**: metadata (owner, permissions, size, where the data blocks are)
- one or more **directory entries** (names) that point to the inode

```bash
ls -i file          # show the inode number
stat file           # "Links: 1" = how many names point to this inode
df -i               # inode usage per filesystem
```

`rm` doesn't delete data. It removes a **name** (`unlink`). The kernel frees
the inode and its blocks only when **both** of these are true:

1. the link count is 0 (no names left), **and**
2. no process has the file **open**

So when a running program has a log file open and you `rm` it, the name
disappears, `du` can't see it, but the program keeps writing and the blocks
stay allocated. `df` asks the filesystem directly, so it still counts them.

```
df  → "how many blocks are allocated?"         (filesystem's view: always right)
du  → "add up the sizes of files I can find"   (walks directory names)
```

---

## 2. Finding deleted-but-open files

### `lsof +L1`

```bash
sudo lsof +L1                 # open files with link count < 1 (= deleted)
sudo lsof +L1 /var            # only on the filesystem holding /var
sudo lsof | grep '(deleted)'  # same idea
```

```
COMMAND    PID USER FD  TYPE DEVICE  SIZE/OFF NLINK  NODE NAME
log-shipp 1465 root  4w  REG   0,85 125829120     0 49071 /var/log/app/debug.log (deleted)
                     │                  │         │
                     │                  │         └─ 0 names left
                     │                  └─ 120 MB still allocated
                     └─ file descriptor 4, opened for writing
```

### Through `/proc`

Every open file of a process is a symlink in `/proc/PID/fd/`:

```bash
sudo ls -l /proc/1465/fd
# 3 -> /var/log/app/current.log
# 4 -> /var/log/app/debug.log (deleted)

sudo find /proc/*/fd -lname '*(deleted)' 2>/dev/null      # all processes
```

The data is still reachable through that symlink:

```bash
sudo ls -lL /proc/1465/fd/4      # -L follows the link: shows the real size
sudo cp /proc/1465/fd/4 /root/recovered-debug.log    # ✨ undelete!
```

---

## 3. Getting the space back

### Option A: restart / stop the process

When the process closes the file (on exit or restart), the kernel frees the
space at once.

```bash
sudo systemctl restart myapp     # on a systemd machine
sudo kill PID                    # if it may be stopped
```

### Option B: truncate through the file descriptor (no restart)

```bash
sudo truncate -s 0 /proc/1465/fd/4
# or
sudo sh -c ': > /proc/1465/fd/4'
```

`truncate -s 0` sets the size to 0 and frees the blocks. The process keeps
its open descriptor and continues writing, from offset 0 if it opened the
file in append mode.

Why `sudo sh -c '...'` and not `sudo : > file`? The **redirection** `>` is
done by *your* shell before sudo runs, so it would run without root rights.
Wrapping it in `sh -c` makes the root shell do the redirect.
`echo text | sudo tee file` is the same trick for writing.

### Prevention: don't `rm` live logs

```bash
truncate -s 0 /var/log/app/debug.log     # empty it in place: space freed at once
: > /var/log/app/debug.log               # same
```

…and configure **logrotate** (`/etc/logrotate.d/`). It renames logs and
then either signals the app to reopen them (`postrotate ... kill -HUP`) or
uses `copytruncate`.

```
/var/log/app/*.log {
    daily
    rotate 7
    compress
    missingok
    copytruncate
}
```

---

## 4. "No space left on device" but `df -h` shows free space

You ran out of **inodes**. Every file needs one, and millions of tiny files
(sessions, cache, mail queue) can use them all up.

```bash
df -i
# Filesystem     Inodes  IUsed IFree IUse% Mounted on
# /dev/sda1     3276800 3276800     0  100% /
```

Find where the files are:

```bash
sudo du --inodes -x -d1 / 2>/dev/null | sort -rn | head      # inodes per directory
find /var/cache/app/sessions -type f | wc -l                 # count files
for d in /var/*/; do echo "$(find "$d" -xdev | wc -l) $d"; done | sort -rn | head
```

---

## 5. Deleting LOTS of files

```bash
rm /var/cache/app/sessions/*/*
# bash: /usr/bin/rm: Argument list too long
```

The shell expands `*` into every file name **before** running `rm`, and the
kernel has a size limit for the argument list (`getconf ARG_MAX`). Ways
around it:

```bash
find DIR -type f -delete                          # best: no arguments at all
find DIR -type f -mtime +2 -delete                # with conditions
find DIR -type f -print0 | xargs -0 rm            # xargs splits into batches
find DIR -type f -exec rm {} +                    # find batches by itself
rm -rf DIR && mkdir DIR                           # everything (careful with permissions)
```

`find` age tests count in **whole days**, rounded down:

| Test | Matches |
|------|---------|
| `-mtime +2` | 3 days old or more (strictly more than 2 full days) |
| `-mtime -2` | less than 2 days old |
| `-mmin +120` | more than 120 minutes old |

Always preview: `find DIR -type f -mtime +2 | wc -l` before adding `-delete`.

---

## 6. Other "invisible" space users

| Cause | How to check |
|-------|--------------|
| deleted-but-open files | `lsof +L1` |
| files **hidden under a mount point** (written before the disk was mounted) | `mount --bind / /mnt/root && du -sh /mnt/root/data` |
| reserved blocks for root (5% on ext4) | `tune2fs -l /dev/sda1 \| grep Reserved` |
| docker images/volumes | `docker system df` |
| systemd journal | `journalctl --disk-usage` |
| snapshots (btrfs/zfs/LVM) | filesystem-specific tools |

---

## 7. Cheat sheet

| Goal | Command |
|------|---------|
| space per filesystem | `df -h` |
| inodes per filesystem | `df -i` |
| space found by walking | `du -shx /` |
| deleted but open | `sudo lsof +L1` |
| open files of a process | `sudo ls -l /proc/PID/fd` |
| free space without restart | `sudo truncate -s 0 /proc/PID/fd/N` |
| empty a live log | `truncate -s 0 FILE` |
| count files | `find DIR -type f \| wc -l` |
| inodes per dir | `du --inodes -x -d1 DIR \| sort -rn` |
| mass delete | `find DIR -type f -mtime +N -delete` |
