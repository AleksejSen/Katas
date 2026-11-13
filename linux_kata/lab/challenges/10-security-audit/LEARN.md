# Learn: auditing a system with find, grep and sed

Most security and config work comes down to three questions:

- **Where** is it? → `find` (by name, age, owner, permissions)
- **What's inside?** → `grep` (search contents)
- **Change it everywhere** → `sed -i` (edit in place)

Combined with pipes and `xargs`, they let you audit and fix hundreds of
files in seconds, and break hundreds of files just as fast. Always
**preview before you change**.

---

## 1. `grep` across many files

```bash
grep -r 'db_password' /etc/app             # recursive: file:line
grep -rn 'db_password' /etc/app            # + line numbers
grep -rl 'db_password' /etc/app            # only file names (-l = list)
grep -rL 'debug=' /etc/app                 # files that DON'T contain it
grep -rc 'debug=true' /etc/app             # count per file
grep -ri 'password' /etc/app               # case-insensitive
grep -rw 'debug' /etc/app                  # whole word only
grep -rE 'pass(word)?=' /etc/app           # extended regex
grep -rn --include='*.conf' 'debug' /etc/app          # only .conf files
grep -rn --exclude='*.example' 'debug' /etc/app       # skip templates
grep -rn --exclude-dir=.git 'TODO' .                  # skip a directory
grep -rIl 'secret' /srv                    # -I: skip binary files
```

### Anchors make patterns precise

| Pattern | Matches |
|---------|---------|
| `debug=true` | also `debug=true_maybe`, `mydebug=true`, `# debug=true` |
| `^debug=true` | only at line start |
| `^debug=true$` | the whole line is exactly `debug=true` |
| `^\s*debug\s*=\s*true` | tolerates spaces: `  debug = true` |

### Hunting for secrets

```bash
sudo grep -rniE '(password|passwd|secret|api_key|token)\s*[=:]' /etc /srv /opt 2>/dev/null
sudo grep -rlE 'BEGIN (RSA|OPENSSH) PRIVATE KEY' / 2>/dev/null
grep -rn 'AKIA[0-9A-Z]{16}' -E .                   # AWS access key IDs
```

---

## 2. `find` for audits

### By time

| Test | Meaning |
|------|---------|
| `-mtime -1` | content modified in the last 24 h |
| `-mmin -60` | modified in the last 60 minutes |
| `-ctime -1` | inode changed (content, permissions, owner) in 24 h |
| `-newer FILE` | modified after FILE was |
| `-newermt '2024-03-14 10:00'` | modified after a date |

```bash
find /etc -type f -mtime -1                       # config changed today
find /etc/app -type f -mmin -1440 | sort
find / -xdev -type f -newermt '2024-03-14' 2>/dev/null    # changed since a date
find /etc -type f -mtime -1 -printf '%TY-%Tm-%Td %TH:%TM %p\n' | sort   # with timestamps
```

Timestamps: **mtime** = content changed, **ctime** = metadata changed (also
updated by content changes), **atime** = last read (often disabled).
`stat FILE` shows all three.

⚠ Editing a file (even with `sed -i` changing nothing important) updates its
mtime. Collect timeline evidence **before** you change things.

### By permission and owner

```bash
find / -xdev -type f -perm -4000 2>/dev/null       # SUID (runs as file owner)
find / -xdev -type f -perm -2000 2>/dev/null       # SGID
find / -xdev -type f -perm /6000 -ls 2>/dev/null   # either one, with details
find / -xdev -type f -perm -o+w 2>/dev/null        # world-writable files
find / -xdev -nouser -o -nogroup 2>/dev/null       # owner/group deleted
find /home -type f -name 'authorized_keys' -ls     # who can SSH in as whom
find / -xdev -name '.*' -path '*/tmp/*' 2>/dev/null   # hidden files in tmp dirs
```

`-xdev` = don't cross into other filesystems (skips /proc, /sys, network mounts).

---

## 3. SUID: why it matters

A **SUID** binary runs with the **owner's** privileges, no matter who starts
it. `/usr/bin/passwd` is SUID root because it must write `/etc/shadow`.

```bash
ls -l /usr/bin/passwd
# -rwsr-xr-x 1 root root ... /usr/bin/passwd
#    ^ s = SUID + executable
```

If a program that can run other commands (`find`, `vim`, `python`, `bash`,
`cp`...) is SUID root, **any user can become root**:

```bash
./suid-find . -exec /bin/sh -p \; -quit     # -p: keep the effective UID
```

Attackers who briefly get root often leave a SUID copy behind as a backdoor.

**Audit:** keep a list of the expected SUID files and compare:

```bash
find / -xdev -type f -perm -4000 2>/dev/null | sort > /root/suid-now.txt
diff /root/suid-baseline.txt /root/suid-now.txt
```

Fix: `chmod u-s FILE` (remove SUID) or `chmod 755 FILE`. Keep the file as
evidence; don't delete it during an investigation.

Reference: https://gtfobins.github.io lists which binaries can be abused.

---

## 4. Orphaned files: `-nouser` / `-nogroup`

When an account is deleted with `userdel` (without `-r`), its files remain,
owned by a bare UID number. If a **new** account later gets the same UID, it
silently inherits those files.

```bash
find / -xdev \( -nouser -o -nogroup \) -ls 2>/dev/null
ls -ln FILE                          # numeric owner
sudo find /opt/legacy \( -nouser -o -nogroup \) -exec chown root:root {} +
```

---

## 5. `sed`: edit text in place

```bash
sed 's/old/new/' file           # replace the first match per line, print result
sed 's/old/new/g' file          # replace all matches per line
sed -n 's/old/new/p' file       # print only changed lines (great for previewing)
sed -i 's/old/new/g' file       # ⚠ edit the file in place
sed -i.bak 's/old/new/g' file   # in place, keep file.bak as backup
sed -E 's/(port)=([0-9]+)/\1=9\2/' file   # groups with -E: \1 \2
sed '/^#/d' file                # delete comment lines
sed '/^\s*$/d' file             # delete blank lines
sed -i '/db_password=/d' file   # delete lines containing a pattern
sed -i '3i new line' file       # insert before line 3
sed -i '$a last line' file      # append at the end
sed -n '10,20p' file            # print lines 10-20
```

The delimiter can be any character. Handy for paths: `sed 's|/old/path|/new/path|g'`.

### Safe workflow for a mass change

```bash
# 1. which files?
grep -rl --include='*.conf' '^debug=true$' /etc/app
# 2. what will change? (no -i: prints to screen)
grep -rl --include='*.conf' '^debug=true$' /etc/app | xargs sed -n 's/^debug=true$/debug=false/p'
# 3. back up
sudo tar -czf /root/etc-app-$(date +%F).tgz /etc/app
# 4. apply
grep -rl --include='*.conf' '^debug=true$' /etc/app | sudo xargs sed -i 's/^debug=true$/debug=false/'
# 5. verify
grep -rn --include='*.conf' 'debug' /etc/app
```

---

## 6. `xargs` and `find -exec`: acting on lists of files

```bash
find /etc/app -name '*.conf' -exec sed -i 's/a/b/' {} +       # many files per sed call
find /etc/app -name '*.conf' -exec grep -l 'debug=true' {} \; # one call per file
grep -rl PATTERN DIR | xargs sed -i 's/x/y/'                  # file list from grep
find DIR -name '*.log' -print0 | xargs -0 gzip                # safe with spaces in names
grep -rlZ PATTERN DIR | xargs -0 sed -i 's/x/y/'              # grep's NUL output (-Z)
xargs -n1 / xargs -P4                                         # 1 arg per call / 4 in parallel
```

Without `-print0`/`-0`, file names containing spaces are split into pieces.

---

## 7. Users from `/etc/passwd`

```bash
awk -F: '$7 == "/bin/bash" {print $1}' /etc/passwd | sort      # users with bash
awk -F: '$3 == 0 {print $1}' /etc/passwd                        # UID 0 = root-equivalent!
awk -F: '$3 >= 1000 && $7 !~ /nologin|false/ {print $1}' /etc/passwd   # login-capable humans
cut -d: -f7 /etc/passwd | sort | uniq -c                         # shells in use
sudo awk -F: '$2 == "" {print $1}' /etc/shadow                  # accounts with NO password
getent group sudo                                                # who's an admin
```

Any account besides `root` with UID 0 is a red flag.

---

## 8. Audit checklist (one-liners)

```bash
awk -F: '$3==0' /etc/passwd                               # extra root accounts
getent group sudo wheel                                   # admins
sudo find / -xdev -perm -4000 -type f 2>/dev/null         # SUID
sudo find / -xdev -perm -o+w -type f 2>/dev/null          # world-writable
sudo find / -xdev \( -nouser -o -nogroup \) 2>/dev/null   # orphans
sudo find /etc -mtime -1 -type f                          # recent config changes
sudo ss -tulnp                                            # listening services (ch. 06)
sudo grep -r . /etc/cron* /var/spool/cron 2>/dev/null     # scheduled jobs (ch. 08)
last -n 20; sudo lastb -n 20                              # logins / failed logins
```

## 9. Cheat sheet

| Goal | Command |
|------|---------|
| files containing X | `grep -rl X DIR` |
| only some file types | `--include='*.conf'` |
| exact whole line | `'^key=value$'` |
| preview a replacement | `sed -n 's/a/b/p' FILE` |
| replace in many files | `grep -rl X DIR \| xargs sed -i 's/X/Y/'` |
| changed in 24 h | `find DIR -type f -mtime -1` |
| SUID files | `find / -xdev -perm -4000 -type f` |
| remove SUID | `chmod u-s FILE` |
| orphaned files | `find DIR -nouser -o -nogroup` |
| bash users | `awk -F: '$7=="/bin/bash"{print $1}' /etc/passwd` |
