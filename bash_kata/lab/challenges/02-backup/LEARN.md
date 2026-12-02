# Learn: backup scripts

A backup script that cron runs every night has to be boring and reliable:
predictable names, nothing unwanted inside, old copies cleaned up, and no
chaos when two runs overlap.

---

## 1. tar for backups

```bash
tar -czf out.tar.gz dir/                 # create, gzip, to file
tar -tzf out.tar.gz                      # list
tar -xzf out.tar.gz -C /restore          # extract into /restore

tar -czf /backups/site.tar.gz -C /srv site     # paths start with site/
tar -czf out.tar.gz --exclude='*.tmp' --exclude='cache' dir
tar -czf out.tar.gz --exclude-vcs dir          # skip .git and friends
```

- `-C DIR` = "cd into DIR first". Archive **relative** paths, so a restore
  goes wherever you want it.
- `--exclude=PATTERN` is matched against every path component and the
  file name; `cache` excludes any directory or file called `cache`.
  `--exclude='site/cache'` excludes just that one.
- Put options **before** the files to archive.

## 2. Names that sort by time

```bash
stamp=$(date +%Y%m%d-%H%M%S)         # 20240107-010000
archive=$dest/$name-$stamp.tar.gz
stamp=${BACKUP_STAMP:-$(date +%Y%m%d-%H%M%S)}   # overridable for tests
```

Big-endian dates (year first) sort correctly as text, so `ls | sort` lists
backups oldest first. Avoid `:` in file names (trouble with scp, Windows).

## 3. Retention: keep the N newest

```bash
mapfile -t all < <(ls "$dest/$name"-*.tar.gz 2>/dev/null | sort)
if (( ${#all[@]} > keep )); then
    rm -f -- "${all[@]:0:${#all[@]}-keep}"     # all but the last KEEP
fi

# the same with find, by age instead of count:
find "$dest" -name "$name-*.tar.gz" -mtime +30 -delete
```

Count-based retention never deletes your only backup when the job has been
failing for a month; age-based retention might.

## 4. Locking: one run at a time

If last night's backup is still running when the next one starts, both
write to the same place. A lock prevents that:

```bash
lock=$dest/.backup.lock
mkdir "$lock" 2>/dev/null || { echo "error: another backup is running" >&2; exit 1; }
trap 'rmdir "$lock"' EXIT     # AFTER getting it: never remove someone else's lock
```

`mkdir` is **atomic**: when two processes try at the same moment, exactly
one succeeds. "Check if a file exists, then create it" is not atomic; both
can pass the check.

The other standard tool is `flock`, which holds a lock on an open file and
releases it automatically when the process dies (even with `kill -9`):

```bash
exec 9> /var/lock/backup.lock
flock -n 9 || { echo "already running" >&2; exit 1; }
# ... the lock is held until the script exits
```

A stale `mkdir` lock (left by a `kill -9` or a crash) must be removed by
hand; `flock` locks can't go stale. Production scripts often write their
PID into the lock and check whether that PID is still alive.

## 5. Making it cron-proof

```bash
#!/usr/bin/env bash
set -euo pipefail
exec >> /var/log/backup.log 2>&1         # cron has no terminal
PATH=/usr/local/bin:/usr/bin:/bin        # cron's PATH is minimal
umask 077                                # archives readable only by the owner
```

```
# crontab -e
15 2 * * *  /usr/local/bin/backup.sh -n 14 /srv/site /backups
```

And test the **restore**, not just the backup: a backup you have never
restored is a hope, not a backup.

```bash
tmp=$(mktemp -d); tar -xzf "$archive" -C "$tmp" && diff -r "$tmp/site" /srv/site
```

## Cheat sheet

| Want | Write |
|------|-------|
| relative paths in the archive | `tar -czf a.tgz -C parent name` |
| leave things out | `--exclude='*.tmp' --exclude='cache'` |
| list / test | `tar -tzf a.tgz` |
| sortable stamp | `date +%Y%m%d-%H%M%S` |
| keep N newest | sort names, delete `"${all[@]:0:${#all[@]}-N}"` |
| lock | `mkdir "$lock" \|\| die`, then `trap 'rmdir "$lock"' EXIT` |
| lock that can't go stale | `exec 9>file; flock -n 9` |
