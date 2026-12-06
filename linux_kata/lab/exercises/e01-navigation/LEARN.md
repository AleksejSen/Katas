# Learn: navigating the filesystem

Linux has **one** directory tree that starts at `/` (root). There are no
drive letters. Disks, USB sticks and network shares are *mounted* somewhere
in that tree.

---

## 1. The standard layout (FHS)

| Path | What lives there |
|------|------------------|
| `/` | the root of everything |
| `/bin`, `/usr/bin` | user commands (`ls`, `cp`, `grep`) |
| `/sbin`, `/usr/sbin` | admin commands (`useradd`, `ip`, `fdisk`) |
| `/etc` | **system configuration** (text files) |
| `/home/<user>` | users' home directories |
| `/root` | root's home directory |
| `/var` | variable data: `/var/log` (logs), `/var/lib` (databases, state), `/var/spool`, `/var/cache` |
| `/tmp` | temporary files, often cleared on reboot. Everyone can write here |
| `/opt` | third-party software installed as a bundle |
| `/srv` | data served by this machine (web sites, FTP) |
| `/usr/local` | software you build or install by hand |
| `/proc` | virtual: running processes and kernel info (`/proc/cpuinfo`) |
| `/sys` | virtual: devices and kernel settings |
| `/dev` | device files (`/dev/sda`, `/dev/null`) |
| `/mnt`, `/media` | mount points for extra disks / removable media |
| `/boot` | kernel and bootloader |
| `/lib`, `/usr/lib` | shared libraries and kernel modules |

On modern distros `/bin`, `/sbin` and `/lib` are symlinks into `/usr`.

## 2. Where am I? `pwd`

```bash
pwd          # print working directory, e.g. /home/student
pwd -P       # physical path: resolves symlinks
echo $PWD    # the same value, as a variable
echo $OLDPWD # the previous directory
```

## 3. Moving: `cd`

```bash
cd /var/log        # absolute path (starts with /)
cd log             # relative path: ./log from wherever you are
cd ..              # parent directory
cd ../..           # two levels up
cd                 # home directory (same as cd ~ and cd $HOME)
cd ~alice          # alice's home directory
cd -               # back to the previous directory (and print it)
cd /etc/ssh/       # trailing slash is fine
```

| Symbol | Means |
|--------|-------|
| `/` | root, or the separator between names |
| `.` | this directory |
| `..` | the parent directory |
| `~` | your home directory |
| `-` | (for `cd`) the previous directory |

**Absolute** paths start with `/` and mean the same from anywhere.
**Relative** paths start from the current directory. From
`/srv/app/releases/v2`, `../../shared` is `/srv/app/shared`: each `..` climbs
one level, then you go down into `shared`.

### A directory stack: `pushd` / `popd`

```bash
pushd /etc/nginx   # go there and remember where you were
pushd /var/log     # stack: /var/log /etc/nginx ~
dirs -v            # show the stack, numbered
popd               # back to /etc/nginx
popd               # back home
```

## 4. Looking around: `ls`

```bash
ls                 # names in the current directory
ls /etc /tmp       # several directories
ls -l              # long format: type+permissions, links, owner, group, size, date, name
ls -a              # all, including hidden (names starting with .) and . ..
ls -A              # all, without . and ..
ls -h -l           # human-readable sizes (4.0K, 12M); -h only matters with -l / -s
ls -t              # sort by modification time, newest first
ls -S              # sort by size, largest first
ls -r              # reverse the sort order (ls -ltr: oldest first, newest at the bottom)
ls -X              # sort by extension
ls -1              # one name per line (the default when output goes to a pipe)
ls -d */           # only directories (the */ glob matches only dirs)
ls -d .*           # only hidden entries
ls -ld /etc        # info about the directory itself, not its content
ls -R              # recursive
ls -i              # inode numbers
ls -F              # add a type marker: / dir, * executable, @ symlink
ls -p              # add / to directories (then `grep -v /` keeps only files)
ls -n              # numeric UID/GID instead of names
ls --time-style=long-iso -l   # 2024-05-01 13:37 dates
ls -lu / ls -lc    # show/sort by access time / status-change time
```

Options combine: `ls -lahtr` = long, all, human sizes, by time, reversed.

### Reading `ls -l`

```
drwxr-x---  2 alice developers 4096 May  1 13:37 reports
-rw-r--r--  1 alice alice      1.2K Apr 30 09:00 notes.txt
lrwxrwxrwx  1 root  root          7 Jan  1  2024 bin -> usr/bin
│└──┬────┘  │ │     │          │    │            └─ name (and symlink target)
│   │       │ │     │          │    └─ modification time
│   │       │ │     │          └─ size in bytes
│   │       │ │     └─ group
│   │       │ └─ owner
│   │       └─ number of hard links
│   └─ permissions: owner / group / others
└─ type: - file, d directory, l symlink, c/b device, s socket, p pipe
```

Hidden files are just files whose names start with a dot (`.bashrc`,
`.ssh/`). Nothing else hides them.

## 5. Seeing the shape: `tree`

```bash
tree                  # whole tree from here
tree -L 2             # only two levels deep
tree -d               # directories only
tree -a               # include hidden files
tree -h               # with sizes
tree -f               # full paths
tree -P '*.log'       # only matching files
tree --noreport       # skip the "N directories, M files" summary
```

The last line of `tree` counts everything: `5 directories, 12 files`.

## 6. Counting things

```bash
ls | wc -l                       # entries here (no hidden ones)
ls -A | wc -l                    # including hidden ones
ls -l /etc | grep -c '^d'        # directories in /etc (lines starting with d)
ls -l /etc | grep -c '^-'        # regular files in /etc
find /etc -maxdepth 1 -mindepth 1 -type d | wc -l   # same as the first, with find
```

`wc -l` counts lines. `grep -c PATTERN` counts only the lines that match,
and `^d` means "starts with d" (grep in e07).

To keep just the first or last line of a listing:

```bash
ls -t | head -n1                 # first line: the newest entry
ls -S | head -n3                 # the three largest
tree | tail -n1                  # last line: the "N directories, M files" summary
```

(`head` and `tail` in detail: e04.)

## 7. Paths and links

```bash
realpath file.txt          # absolute path, all symlinks resolved
readlink link              # the raw target stored in a symlink
readlink -f link           # fully resolved absolute target
basename /var/log/syslog   # syslog
dirname  /var/log/syslog   # /var/log
ls -l link                 # shows: link -> target
stat file                  # inode, size, permissions, all three timestamps
```

A **symlink** stores a path (absolute or relative), not the data. If the
target moves, the link breaks (`ls` shows it in red). `cd` into a symlinked
directory keeps the link name in `pwd`. `pwd -P` shows the real path.

## 8. Creating and removing directories

```bash
mkdir reports                 # one directory
mkdir -p a/b/c                # with all missing parents, no error if it exists
mkdir -p proj/{src,tests,docs}  # brace expansion: three dirs at once
mkdir -m 700 private          # with permissions
rmdir empty_dir               # only works if the directory is empty
rm -r dir                     # remove a directory and everything in it (careful!)
touch file                    # create an empty file / update its timestamp
```

## 9. Speed tips

- `Tab` completes names. Press it constantly.
- `cd -` jumps between two directories.
- `ls -ltr` puts the newest files at the bottom, next to your prompt.
- `CDPATH=.:~:/srv` in `~/.bashrc` lets `cd app` find `/srv/app` from anywhere.
- `shopt -s autocd` lets you type a directory name without `cd`.

## Cheat sheet

**Moving around**

| Command | Does |
|---|---|
| `pwd` | where am I |
| `cd DIR` | go to DIR |
| `cd` | go home |
| `cd -` | go back to previous dir |
| `cd ..` | up one level |
| `pushd DIR` / `popd` / `dirs` | directory stack |

**Listing**

| Command | Does |
|---|---|
| `ls -l` | long format |
| `ls -a` / `-A` | include hidden (without `.` `..`) |
| `ls -h` | human sizes |
| `ls -t` / `-S` | sort by time / size |
| `ls -r` | reverse order |
| `ls -d DIR` / `ls -ld DIR` | the dir itself, not its content |
| `ls -d */` | only directories |
| `ls -R` | recursive |
| `ls -i` | inode numbers |
| `ls -1` | one per line |
| `ls -F` | mark type: `/` `*` `@` |
| `tree -L N` | tree, N levels deep |
| `tree -a` / `-d` / `-h` | hidden / dirs only / sizes |

**Paths**

| Command | Does |
|---|---|
| `realpath f` | absolute path |
| `readlink -f f` | absolute path, symlinks resolved |
| `basename /a/b.txt` | `b.txt` |
| `dirname /a/b.txt` | `/a` |
| `stat f` | all metadata |

**Creating**

| Command | Does |
|---|---|
| `mkdir -p a/b/c` | create with parents |
| `mkdir -p x/{y,z}` | create x/y and x/z |
| `rmdir dir` | remove empty dir |
| `touch f` | create empty file |
