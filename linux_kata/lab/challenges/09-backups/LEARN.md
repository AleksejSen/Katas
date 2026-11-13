# Learn: archives, compression and rsync

Backups, deployments, log shipping and moving data between servers all rely
on three tools: **tar** (bundle many files into one), **gzip/xz/zip**
(compress), and **rsync** (copy efficiently, only what changed).

---

## 1. `tar` basics

tar = **t**ape **ar**chive. It packs files and directories, with their
permissions, owners and timestamps, into one stream. Compression is a
separate step that tar can call for you.

Remember the **main mode** letter:

| Mode | Meaning |
|------|---------|
| `c` | **c**reate an archive |
| `x` | e**x**tract |
| `t` | lis**t** the contents |

Plus modifiers:

| Flag | Meaning |
|------|---------|
| `f FILE` | the archive **f**ile (always last in the group: `-czf name`) |
| `z` | gzip (`.tar.gz` / `.tgz`) |
| `j` | bzip2 (`.tar.bz2`) |
| `J` | xz (`.tar.xz`), smallest, slowest |
| `v` | verbose: print each file |
| `C DIR` | change to DIR first |
| `p` | keep permissions on extract (default for root) |

```bash
tar -czf site.tar.gz website/          # create, gzip
tar -cJf site.tar.xz website/          # create, xz
tar -tzf site.tar.gz                   # list
tar -tvzf site.tar.gz                  # list with details (like ls -l)
tar -xzf site.tar.gz                   # extract here
tar -xzf site.tar.gz -C /tmp/restore   # extract into another directory
tar -xf  site.tar.xz                   # modern GNU tar detects compression on extract
```

Modern tar also guesses the compression from the name with `-a`:
`tar -caf backup.tar.xz dir/`.

---

## 2. Controlling paths inside the archive

tar stores paths **as you give them**:

```bash
cd /; tar -czf /backup/a.tar.gz srv/website       # → srv/website/index.html
tar -czf /backup/a.tar.gz /srv/website            # → srv/website/index.html (leading / stripped, with a warning)
tar -czf /backup/a.tar.gz -C /srv website         # → website/index.html   ✔
tar -czf /backup/a.tar.gz -C /srv/website .       # → ./index.html
```

`-C /srv website` means "cd into /srv, then archive `website`". That's the
cleanest way to get short, relative paths.

Always check before trusting a backup:

```bash
tar -tzf /backup/a.tar.gz | head
```

### Excluding files

```bash
tar -czf site.tar.gz -C /srv \
    --exclude='*.log' \
    --exclude='website/cache' \
    website
```

- Patterns match paths **as stored in the archive** (here `website/cache`).
- `--exclude='cache'` (no slash) excludes **anything** named cache at any depth.
- Put `--exclude` **before** the files to archive. Some tar versions ignore it
  when it comes after.
- `--exclude-vcs` skips `.git`, `.svn`...
- `--exclude-from=list.txt` reads patterns from a file.

---

## 3. Inspecting and partial extraction

```bash
tar -tzf rel.tar.gz                          # all member names
tar -tzf rel.tar.gz | grep -v '/$' | wc -l   # files only (directories end in /)
tar -tvzf rel.tar.gz | grep -c '^-'          # same: '-' = regular file in ls format
tar -tzf rel.tar.gz | grep conf              # find a member

tar -xzf rel.tar.gz -O release-2.4.1/config/app.conf   # print a member to stdout (-O)
tar -xzf rel.tar.gz release-2.4.1/config/app.conf      # extract one member
tar -xzf rel.tar.gz -C /tmp/restore release-2.4.1/config/app.conf
tar -xzf rel.tar.gz --wildcards '*.conf'     # extract by pattern
tar -xzf rel.tar.gz --strip-components=1     # drop the top-level directory
```

Member names must match **exactly** as listed by `-t`, including the
top-level directory and any leading `./`.

### Safety

Before extracting an unknown archive, **list it**. A malicious tarball can
contain `../../etc/passwd` or thousands of files dumped in the current
directory (a "tar bomb").

---

## 4. Compression tools on their own

| Tool | Compress | Decompress | View without unpacking |
|------|----------|------------|------------------------|
| gzip | `gzip f` → `f.gz` | `gunzip f.gz` / `gzip -d` | `zcat`, `zless`, `zgrep` |
| bzip2 | `bzip2 f` | `bunzip2 f.bz2` | `bzcat`, `bzgrep` |
| xz | `xz f` | `unxz f.xz` | `xzcat`, `xzgrep` |
| zip | `zip -r a.zip dir` | `unzip a.zip` | `unzip -l a.zip` |

```bash
gzip access.log              # replaces access.log with access.log.gz
gzip -k access.log           # keep the original
gzip -9 access.log           # best compression (-1 = fastest)
gzip -l access.log.gz        # compressed/uncompressed size and ratio
gzip -t access.log.gz        # test integrity
zcat access.log.gz | grep POST | wc -l
zgrep -c POST access.log.gz
zcat -f access.log*          # read plain and gzipped rotated logs together
```

`unzip -d DIR a.zip` extracts into DIR. `unzip -p a.zip file` prints to stdout.

---

## 5. `rsync`: copy only what changed

rsync compares source and destination and transfers only the differences.
It works locally and over SSH.

```bash
rsync -av SRC/ DEST/                         # archive mode, verbose
rsync -av --delete SRC/ DEST/                # also delete files missing in SRC = exact mirror
rsync -avn --delete SRC/ DEST/               # -n = --dry-run: show what WOULD happen
rsync -av --exclude='*.log' --exclude='cache/' SRC/ DEST/
rsync -avz SRC/ user@server:/backup/site/    # over SSH, compressed in transit
rsync -av --progress big.iso server:/tmp/
rsync -av --partial --append-verify ...      # resume interrupted transfers
```

`-a` (archive) = `-rlptgoD`: recursive, keep symlinks, permissions, times,
group, owner, devices.

### The trailing slash rule (important!)

```bash
rsync -a /srv/website  /backup/mirror/   # → /backup/mirror/website/index.html
rsync -a /srv/website/ /backup/mirror/   # → /backup/mirror/index.html
```

A trailing slash on the **source** means "the **contents** of this
directory". Without it, rsync copies the directory itself.

⚠ `--delete` with the wrong path or a missing slash can wipe the
destination. Always do a `--dry-run` first.

---

## 6. `cp` vs `rsync` vs `tar`

| Need | Use |
|------|-----|
| quick copy of a few files | `cp -a SRC DEST` (`-a` keeps permissions, times, links) |
| repeated sync / mirror | `rsync -a --delete` |
| one-file backup to store or send | `tar -czf` |
| copy a tree over a pipe | `tar -cf - dir \| ssh host 'tar -xf - -C /dest'` |

---

## 7. A tiny backup script

```bash
#!/bin/bash
set -euo pipefail
SRC=/srv/website
DEST=/backup
STAMP=$(date +%F_%H%M)                     # 2024-03-14_0230
tar -czf "$DEST/website-$STAMP.tar.gz" -C "$(dirname "$SRC")" \
    --exclude='*.log' --exclude='*/cache' "$(basename "$SRC")"
tar -tzf "$DEST/website-$STAMP.tar.gz" > /dev/null    # verify it reads back
find "$DEST" -name 'website-*.tar.gz' -mtime +14 -delete   # keep 14 days
```

Schedule it with cron (challenge 08): `30 2 * * * /opt/scripts/backup.sh`.

A backup you haven't **test-restored** is not a backup.

---

## 8. Cheat sheet

| Goal | Command |
|------|---------|
| create .tar.gz | `tar -czf A.tar.gz -C PARENT DIR` |
| exclude | `--exclude='*.log' --exclude='DIR/cache'` |
| list | `tar -tzf A.tar.gz` |
| count files | `tar -tzf A \| grep -v '/$' \| wc -l` |
| print one member | `tar -xzf A -O path/in/archive` |
| extract one member | `tar -xzf A -C DEST path/in/archive` |
| extract all elsewhere | `tar -xzf A -C DEST` |
| gzip / view | `gzip f`, `zcat f.gz`, `zgrep PAT f.gz` |
| mirror | `rsync -a --delete SRC/ DEST/` |
| preview rsync | `rsync -avn --delete SRC/ DEST/` |
