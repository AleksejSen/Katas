# Learn: permissions and ownership

Every file has an **owner**, a **group** and three sets of permissions. Wrong
permissions cause two kinds of incidents. Too tight, and the app can't read
its files. Too loose, and anyone can read your secrets or replace your
scripts.

---

## 1. Reading `ls -l`

```
-rwxr-x---  1 root webteam  512 Jan 10 12:00 deploy.sh
│└┬┘└┬┘└┬┘     │    │
│ │  │  │      │    └─ group
│ │  │  │      └─ owner (user)
│ │  │  └─ others: ---  (no access)
│ │  └─ group:  r-x  (read, execute)
│ └─ user:   rwx  (read, write, execute)
└─ type: - file, d directory, l symlink, c/b device, s socket, p pipe
```

```bash
ls -l file          # long listing
ls -ld dir          # the directory itself, not its contents
stat file           # all details, including octal mode
stat -c '%a %A %U:%G %n' file    # 750 -rwxr-x--- root:webteam file
namei -l /srv/app/config/secrets.env   # permissions of every directory on the path
```

## 2. What r, w, x mean

| Bit | On a file | On a directory |
|-----|-----------|----------------|
| `r` | read the contents | list the names (`ls`) |
| `w` | change the contents | create, delete and rename entries inside |
| `x` | run it as a program | enter it (`cd`) and reach files inside |

Two things that surprise people:

- To read `/srv/app/config/secrets.env` you need `x` on **every directory** on
  the path, plus `r` on the file.
- Deleting a file needs `w` on the **directory**, not on the file. That's why
  world-writable directories are dangerous and need the sticky bit.

## 3. Who is checked

Linux checks **one** class, the first that matches:

1. You are the **owner** → use the user bits
2. You are in the file's **group** → use the group bits
3. Otherwise → use the **others** bits

root skips almost all of these checks.

---

## 4. `chmod` with numbers (octal)

Each class is one digit, the sum of `r=4`, `w=2`, `x=1`:

| Digits | Symbolic | Typical use |
|--------|----------|-------------|
| `0` | `---` | no access |
| `4` | `r--` | read only |
| `5` | `r-x` | read + run / enter |
| `6` | `rw-` | read + write |
| `7` | `rwx` | everything |

```bash
chmod 644 file      # rw-r--r--   normal file
chmod 600 file      # rw-------   private file (keys, secrets)
chmod 755 script    # rwxr-xr-x   program / public directory
chmod 750 script    # rwxr-x---   only owner + group
chmod 700 dir       # rwx------   private directory
chmod -R 755 dir    # recursive (careful: also makes all files executable)
```

## 5. `chmod` with symbols

Format: **who** (`u` `g` `o` `a`) + **op** (`+` add, `-` remove, `=` set exactly) + **perms**.

```bash
chmod u+x script        # add execute for the owner
chmod o-w file          # remove write for others, nothing else changes
chmod g=rx file         # group gets exactly r-x
chmod u=rw,go= file     # same as 600
chmod a+r file          # everyone may read
chmod -R g+rX dir       # capital X: execute only on directories
                        # (and on files that are already executable)
```

**Numbers set everything. Symbols change only what you name.** When you must
keep a file's other bits, as in "only remove world-write", use symbols.

---

## 6. Ownership: `chown` and `chgrp`

```bash
sudo chown alice file              # change owner
sudo chown alice:developers file   # owner and group
sudo chown :developers file        # only group (same as chgrp)
sudo chgrp developers file
sudo chown -R www-data:www-data /srv/app/uploads   # recursive
sudo chown --reference=a.txt b.txt # copy ownership from another file
```

Only root can give a file away to another user. A normal user may change the
group of their own files, but only to a group they are in.

---

## 7. Special bits: setuid, setgid, sticky

| Bit | Octal | Symbolic | On a file | On a directory |
|-----|-------|----------|-----------|----------------|
| setuid | `4000` | `u+s` | runs as the file's **owner** (e.g. `/usr/bin/passwd` runs as root) | (ignored) |
| setgid | `2000` | `g+s` | runs with the file's group | **new files inherit the directory's group** |
| sticky | `1000` | `+t` | (ignored) | only the file's owner (or root) may delete it |

```bash
chmod 2770 /srv/shared      # setgid shared team directory  → drwxrws---
chmod g+s  /srv/shared      # same bit, symbolic
chmod 1777 /srv/app/tmp     # world-writable but sticky      → drwxrwxrwt
chmod +t   /srv/app/tmp
ls -ld /tmp                 # drwxrwxrwt  ← the classic example
```

In `ls -l`, the special bit replaces the `x`:
- `s` = special bit + x is set
- `S` = special bit set, but **no** x (usually a mistake)
- `t` / `T` = the same for sticky

**Shared team directory recipe:**

```bash
sudo groupadd webteam
sudo usermod -aG webteam dev1
sudo mkdir /srv/shared
sudo chown root:webteam /srv/shared
sudo chmod 2770 /srv/shared
```

Now every file created inside belongs to `webteam`, so teammates can open
each other's files.

---

## 8. umask: default permissions for new files

New files start at `666`, new directories at `777`. Then the **umask** bits
are removed:

```bash
umask           # 0022 typical → files 644, directories 755
umask 027       # files 640, directories 750 (this shell only)
```

Make it permanent in `~/.bashrc` or system-wide in `/etc/login.defs`.

---

## 9. Finding files by permission (security audits)

`find -perm` has three forms:

| Form | Matches when |
|------|--------------|
| `-perm 644` | mode is **exactly** 644 |
| `-perm -o+w` or `-perm -0002` | **all** listed bits are set (others have write) |
| `-perm /u+s,g+s` or `-perm /6000` | **any** listed bit is set |

```bash
find /srv -perm -o+w                       # world-writable (files and dirs)
find /srv -type f -perm -o+w               # files only
find /srv -type d -perm -o+w ! -perm -1000 # world-writable dirs WITHOUT sticky
find / -perm -4000 -type f 2>/dev/null     # setuid programs
find /srv ! -user www-data                 # not owned by www-data
find / -nouser -o -nogroup 2>/dev/null     # owner/group no longer exists

# Count, then fix in one pass
find /srv/app -type f -perm -o+w | wc -l
find /srv/app -type f -perm -o+w -exec chmod o-w {} +
```

`-exec cmd {} +` passes many files to one `cmd` call. `-exec cmd {} \;` runs
`cmd` once per file. Both are fine; `+` is faster.

---

## 10. ACLs (when owner/group/others is not enough)

```bash
setfacl -m u:alice:rw file       # give alice rw without changing group
setfacl -m g:ops:rx dir
setfacl -d -m g:webteam:rwx dir  # default ACL for new files in dir
getfacl file
setfacl -b file                  # remove all ACLs
```

A `+` at the end of the mode in `ls -l` (`-rw-rw-r--+`) means the file has an ACL.

---

## 11. Cheat sheet

| Goal | Command |
|------|---------|
| private file | `chmod 600 f` |
| executable for owner+group | `chmod 750 f` |
| remove one bit | `chmod o-w f` |
| recursive owner change | `chown -R user:group dir` |
| shared group directory | `chown :grp dir && chmod 2770 dir` |
| /tmp-like directory | `chmod 1777 dir` |
| find world-writable | `find DIR -perm -o+w` |
| find setuid | `find / -perm -4000 -type f` |
| verify | `stat -c '%a %U:%G %n' f` |
