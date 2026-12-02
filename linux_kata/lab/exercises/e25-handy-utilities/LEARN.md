# Learn: handy utilities

Small coreutils and friends that each do one job well. None of them is
hard. The trick is knowing they exist, so you don't write a 20-line
script for a one-liner.

(`seq` and friends for generating input are in e06, and `date` and time
zones in e20.)

---

## 1. Paths: `basename`, `dirname`, `realpath`, `mktemp`

```bash
basename /var/log/nginx/access.log.2.gz        # access.log.2.gz
basename /var/log/nginx/access.log.2.gz .gz    # access.log.2   (strip a suffix)
basename -s .log a.log b.log                   # several at once: a  b
dirname /var/log/nginx/access.log.2.gz         # /var/log/nginx
realpath links/current                         # absolute path, all symlinks resolved
readlink -f links/current                      # the same
readlink links/current                         # only ONE level: v1.4
realpath --relative-to=/etc /etc/nginx/sites-enabled/default
```

In scripts, bash can do the same without starting a process:

```bash
f=/var/log/nginx/access.log.2.gz
echo "${f##*/}"      # basename: remove the longest */ prefix
echo "${f%/*}"       # dirname:  remove the shortest /* suffix
echo "${f%.gz}"      # strip a suffix
dir=$(cd "$(dirname "$0")" && pwd)    # the directory a script lives in
```

**Temporary files**: never use fixed names like `/tmp/myscript.tmp`.
Another user can create it first (as a symlink to something of yours).
Use `mktemp`:

```bash
tmp=$(mktemp)                     # /tmp/tmp.Xa81kQ, mode 600, unique
dir=$(mktemp -d)                  # a directory, mode 700
tmp=$(mktemp /tmp/backup.XXXXXX)  # your own pattern
trap 'rm -rf "$dir" "$tmp"' EXIT  # clean up whatever happens
```

## 2. Comparing: `diff`, `cmp`, `comm`

```bash
diff a b                    # classic format: what to change in a to get b
diff -u a b                 # UNIFIED format: what patches and code reviews use
diff -u a b > fix.patch
diff -r dir1 dir2           # recursive
diff -rq dir1 dir2          # only which files differ
diff -y a b | less          # side by side (-W 160 for width)
diff -w a b                 # ignore whitespace differences
diff <(ssh web1 cat /etc/nginx/nginx.conf) <(ssh web2 cat /etc/nginx/nginx.conf)
vimdiff a b                 # interactive
```

Reading `diff -u`:

```
--- app.conf.orig     ← old file
+++ app.conf          ← new file
@@ -1,5 +1,6 @@      ← hunk: old lines 1-5, new lines 1-6
 # app.conf           ← context (unchanged, starts with a space)
-listen = 0.0.0.0:8080 ← removed
+listen = 127.0.0.1:8080 ← added
```

`diff` exit status: 0 = same, 1 = different, 2 = trouble. Useful in
scripts: `diff -q a b >/dev/null || echo changed`.

**Binary files**: `cmp`

```bash
cmp a.bin b.bin             # a.bin b.bin differ: byte 1501, line 3
cmp -s a b && echo same     # silent, just the exit status
cmp -l a.bin b.bin | head   # every differing byte (octal values)
```

**Sorted lists**: `comm` prints three columns: only in file 1, only in
file 2, in both. Hide columns with `-1 -2 -3`:

```bash
comm -23 old.txt new.txt    # only in old  (removed)
comm -13 old.txt new.txt    # only in new  (added)
comm -12 old.txt new.txt    # in both
comm -23 <(sort a) <(sort b)   # inputs MUST be sorted
```

## 3. Patching: `patch`

```bash
patch -p1 --dry-run < fix.patch   # test
patch -p1 < fix.patch             # apply (-p1: strip the "a/" "b/" prefix of the paths)
patch -R -p1 < fix.patch          # undo (reverse)
patch app.conf < fix.patch        # apply to an explicitly named file
patch -o out.conf app.conf.orig fix.patch   # write the result elsewhere
```

`.rej` files = hunks that didn't fit (the file had changed too much).
`git diff` / `git apply` use the same format.

## 4. Splitting and joining

```bash
split -l 1000 big.log part_          # part_aa part_ab ... 1000 lines each
split -b 100M backup.tar.gz bk_      # by size (for upload limits, FAT32 USB sticks)
split -n 4 file                      # into 4 equal parts
split -d -l 1000 big.log part_       # numeric suffixes: part_00 part_01
cat part_* > big.log                 # join (the glob sorts them correctly)
csplit file '/^---$/' '{*}'          # split at a pattern
```

## 5. Raw bytes: `dd`, `xxd`, `od`, `base64`

`dd` copies blocks, with byte-exact control of offsets:

```bash
dd if=/dev/zero of=10M.img bs=1M count=10            # a 10 MiB file of zeros
dd if=firmware.bin bs=1 skip=512 count=15 status=none   # 15 bytes from offset 512
dd if=/dev/sda of=mbr.bin bs=512 count=1             # back up the MBR
sudo dd if=ubuntu.iso of=/dev/sdX bs=4M status=progress conv=fsync   # write a USB stick
```

`if`=input, `of`=output, `bs`=block size, `count`=blocks, `skip`=blocks
to skip in the input, `seek`=in the output, `conv=notrunc`=don't
truncate the output. **`dd` to the wrong `of=` destroys a disk without
asking.** Check `lsblk` twice.

Look at bytes:

```bash
xxd file | head                # hex + ASCII
xxd -l 64 file                 # only the first 64 bytes
xxd -p -l 4 file               # plain hex: 1f8b0800
xxd -r -p hex.txt > file       # hex → binary
od -An -tx1 -N4 file           # the same with od (POSIX, always there)
od -c file | head              # as characters, shows \n \t \r
hexdump -C file | head         # canonical hex+ASCII
file mystery.bin               # guesses the type from the "magic" first bytes
```

Common magic bytes: `1f8b` gzip, `504b0304` zip (also docx, jar),
`7f454c46` ELF executable, `25504446` `%PDF`, `89504e47` PNG,
`ffd8ff` JPEG, `fd377a58` xz.

`base64`: binary ↔ text (e-mail, JSON, Kubernetes secrets, HTTP basic auth):

```bash
base64 file > file.b64
base64 -d file.b64 > file
echo -n 'user:pass' | base64          # dXNlcjpwYXNz  (-n: no trailing newline!)
kubectl get secret x -o jsonpath='{.data.password}' | base64 -d
```

## 6. Text conversions

```bash
numfmt --to=iec 1048576           # 1.0M  (binary: K = 1024)
numfmt --to=si 1000000            # 1.0M  (decimal: K = 1000)
numfmt --from=iec 2G              # 2147483648
du -sb * | numfmt --to=iec --field=1    # convert one column
nl file                           # number non-empty lines (cat -n numbers all)
rev file                          # reverse each line: rev | cut -d. -f1 | rev = last field
tac file                          # reverse the order of lines
fold -w 80 -s file                # wrap long lines at spaces
fmt -w 72 file                    # reflow paragraphs
expand / unexpand                 # tabs ↔ spaces
```

**Character encodings**: Linux uses UTF-8. Files from old Windows systems
are often Latin-1 (ISO-8859-1) or Windows-1252, and their `ö` shows up as
`�`.

```bash
file -i cities.txt                        # charset=iso-8859-1
iconv -f latin1 -t utf-8 in.txt > out.txt
iconv -f utf-16 -t utf-8 export.csv > export-utf8.csv
iconv -l                                  # all known encodings
sed -i 's/\r$//' file                     # Windows line endings (CRLF) → Unix (or: dos2unix)
```

**Templates with `envsubst`** (package gettext-base) replace `$VAR` and
`${VAR}` with environment values:

```bash
export APP_PORT=8080
envsubst < nginx.conf.tpl > nginx.conf                  # ALL variables (unknown ones → empty!)
envsubst '${APP_PORT} ${APP_HOST}' < tpl > out          # only these: $app etc. stay
APP_PORT=8080 envsubst '${APP_PORT}' < tpl > out        # variable just for this command
```

## 7. Time limits, repetition, background

```bash
timeout 5 cmd                  # kill after 5 s; exit status 124 if it timed out
timeout -s KILL 30 cmd         # send KILL instead of TERM
timeout -k 5 30 cmd            # TERM after 30 s, KILL 5 s later if still alive
watch -n 2 'ss -s'             # re-run every 2 s, full screen
watch -d -n 1 free -h          # -d: highlight what changed
time cmd                       # real (wall clock) vs user + sys (CPU)
nohup long-job.sh > job.log 2>&1 &    # survives logout (or: tmux, systemd-run)
sleep 1.5; sleep 2m
```

`time` read: **real ≫ user + sys** means the program waited (disk,
network, sleep). **user + sys ≈ real** means it was busy on the CPU.

## 8. Checksums and duplicates

```bash
sha256sum file                       # integrity (md5sum: legacy, still common for non-security uses)
sha256sum -c SHA256SUMS              # verify a list (e14)
sha256sum * | sort | uniq -w64 -D    # duplicates: -w64 = compare only the hash, -D = print all repeated
sha256sum * | sort | uniq -w64 --all-repeated=separate   # groups separated by blank lines
find . -type f -exec sha256sum {} + | sort > before.txt  # snapshot a tree, compare later with diff
```

## 9. Locking: `flock`

Cron starts a job every 5 minutes. If one run takes 7 minutes, two run
at once and may corrupt each other's work. `flock` holds a lock file
while the command runs:

```bash
flock -n /var/lock/backup.lock /usr/local/bin/backup.sh   # -n: if locked, give up at once (exit 1)
flock -w 60 /var/lock/backup.lock cmd                     # wait up to 60 s for the lock
*/5 * * * * flock -n /var/lock/backup.lock /usr/local/bin/backup.sh    # in a crontab
```

Inside a script, lock the script itself:

```bash
exec 9> /var/lock/myscript.lock
flock -n 9 || { echo "already running"; exit 1; }
# ... the rest runs at most once at a time
```

(systemd timers never start a service that's still running, so they don't
need this.)

## Cheat sheet

| Command | Does |
|---|---|
| `basename P .ext` / `dirname P` | file part / directory part |
| `realpath P` / `readlink -f P` | resolve symlinks |
| `mktemp` / `mktemp -d` | safe temp file / dir |
| `diff -u a b` / `diff -rq d1 d2` | unified diff / compare trees |
| `patch -p1 < x.patch` / `-R` | apply / undo |
| `cmp a b` | first differing byte |
| `comm -23 a b` | lines only in a (sorted input) |
| `split -l N f pre_` / `-b 100M` | split by lines / size |
| `dd if= of= bs= count= skip= seek=` | copy bytes |
| `xxd` / `xxd -p -l N` / `od -c` | hex dump |
| `base64` / `base64 -d` | encode / decode |
| `numfmt --to=iec` | 1048576 → 1.0M |
| `iconv -f latin1 -t utf-8` | convert encoding |
| `envsubst '${A}' < tpl` | fill a template |
| `timeout 5 cmd` | limit run time (124) |
| `watch -n 2 -d cmd` | repeat and highlight |
| `time cmd` | real vs CPU time |
| `sha256sum * \| sort \| uniq -w64 -D` | duplicates |
| `flock -n lockfile cmd` | never run twice at once |
