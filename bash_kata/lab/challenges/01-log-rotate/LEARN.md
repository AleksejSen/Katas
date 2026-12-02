# Learn: log rotation

A log file that is never rotated fills the disk. **Rotation** renames the
current log, starts a fresh empty one, compresses older copies and deletes
the oldest. Linux does this with `logrotate`; writing it yourself is a
good exercise in careful file handling.

---

## 1. The scheme

With KEEP=3, every run does this:

```
before                     after
app.log        (new data)  app.log        (empty, same mode)
app.log.1                  app.log.1      <- was app.log
app.log.2.gz               app.log.2.gz   <- was app.log.1, now gzipped
app.log.3.gz               app.log.3.gz   <- was app.log.2.gz
                           (old app.log.3.gz deleted)
```

Order matters: work from the **oldest** file to the newest, so nothing is
overwritten:

```bash
rm -f "$f.$keep.gz"                          # oldest falls off
for (( n = keep - 1; n >= 2; n-- )); do      # count DOWN
    if [[ -e $f.$n.gz ]]; then mv "$f.$n.gz" "$f.$((n + 1)).gz"; fi
done
```

The newest rotated copy (`.1`) stays uncompressed: a program may still be
writing to it for a moment after the rename (it keeps its open file
handle). The next run compresses it.

## 2. The tools

```bash
gzip file                 # file -> file.gz (the original is removed)
gzip -c file > out.gz     # compress to stdout, keep the original
gzip -k file              # keep the original (newer gzip)
zcat file.gz              # read without decompressing to disk
zgrep ERROR file.gz       # grep inside

stat -c %a file           # permissions as a number: 640
stat -c '%U:%G' file      # owner:group
: > file                  # create or truncate to 0 bytes
truncate -s 0 file        # same
install -m 640 /dev/null file   # create an empty file with a mode
[[ -s file ]]             # true if the file exists and is NOT empty
```

## 3. Looping over files safely

```bash
shopt -s nullglob              # no match -> the loop body never runs
for f in "$dir"/*.log; do      # quote the variable part, not the glob
    name=${f##*/}              # strip the directory
    ...
done
```

- `"$dir"/*.log` only matches files directly in `$dir`, not in
  subdirectories.
- Names with spaces are fine as long as every use is quoted: `"$f"`,
  `"$f.1"`.

## 4. Strict mode pitfalls

```bash
set -e
[[ -e $f.1 ]] && gzip "$f.1"   # if $f.1 does not exist, the && list
                               # fails, and as the last command of a
                               # function or loop this can stop the script
if [[ -e $f.1 ]]; then gzip "$f.1"; fi    # always safe
```

## 5. The real thing: logrotate

```
# /etc/logrotate.d/myapp
/var/log/myapp/*.log {
    daily
    rotate 7           # KEEP
    compress
    delaycompress      # don't compress .1 yet (like this challenge)
    missingok
    notifempty         # skip empty logs
    create 0640 myapp adm
    postrotate
        systemctl reload myapp
    endscript
}
```

`logrotate -d /etc/logrotate.d/myapp` shows what it would do (dry run).
Programs that keep the log open need either a signal to reopen it
(`postrotate`) or `copytruncate` (copy, then truncate in place).

## Cheat sheet

| Want | Write |
|------|-------|
| oldest first | `for (( n = keep-1; n >= 2; n-- ))` |
| compress / read | `gzip -c f > f.gz` / `zcat f.gz` |
| mode of a file | `stat -c %a f` |
| new empty file with mode | `: > f; chmod "$mode" f` |
| skip empty | `[[ -s $f ]] \|\| continue` |
| no match, no loop | `shopt -s nullglob` |
