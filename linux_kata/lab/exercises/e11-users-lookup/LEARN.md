# Learn: looking up users, groups and other system databases

Challenge 01's guide (`kata learn 1`) shows how to **change** accounts.
This one is about **reading** them quickly and correctly. Section 8 shows
how to change a login shell and how to repair a broken account.

---

## 1. The account databases

| File | One line per | Fields (`:`-separated) |
|------|--------------|------------------------|
| `/etc/passwd` | user | `name:x:UID:GID:GECOS:home:shell` |
| `/etc/group` | group | `name:x:GID:member1,member2` |
| `/etc/shadow` | user (root only) | `name:hash:lastchange:min:max:warn:inactive:expire:` |

```
kate:x:2001:2001:Kate Karlsson,,,:/home/kate:/bin/bash
  1  2   3    4        5               6         7
```

The GECOS field (5) can hold several comma-separated parts (full name,
room, phone). The first part is the full name.

## 2. `getent`: ask the system, not the file

`getent DATABASE [KEY]` queries the **Name Service Switch** (NSS,
`/etc/nsswitch.conf`). On a laptop the answer comes from `/etc/passwd`. On
a company server it may also come from LDAP, Active Directory or SSSD, and
those users **are not in `/etc/passwd`**. `getent` sees them all, `cat` does
not.

```bash
getent passwd                 # all users (local + directory services)
getent passwd kate            # one user by name
getent passwd 2001            # ... or by UID
getent group                  # all groups
getent group e11devs          # one group: name:x:GID:members
getent group 2001             # by GID
getent shadow kate            # needs root
getent hosts localhost        # host name -> IP (/etc/hosts, then DNS)
getent ahosts example.com     # all addresses (IPv4 + IPv6)
getent services ssh           # service name -> port/protocol (/etc/services)
getent services 443           # port -> service name
getent protocols tcp          # protocol numbers
getent netgroup / networks / ethers   # rarer databases
```

Exit code 2 means "not found", which makes it handy in scripts:

```bash
getent passwd alice >/dev/null || echo "no such user"
```

### Pulling out fields

```bash
getent passwd | cut -d: -f1                       # usernames
getent passwd kate | cut -d: -f6                  # kate's home
getent passwd kate | cut -d: -f6,7                # home:shell
getent passwd kate | cut -d: -f5 | cut -d, -f1    # full name
getent group e11devs | cut -d: -f4                # supplementary members (comma list)
getent group e11devs | cut -d: -f4 | tr ',' '\n'  # one per line

getent passwd | awk -F: '$3 == 0 {print $1}'                        # UID 0 accounts
getent passwd | awk -F: '$3 >= 1000 && $3 < 65534 {print $1}'       # humans
getent passwd | awk -F: '$7 ~ /(nologin|false)$/ {print $1}'        # can't log in
getent passwd | awk -F: '$7 !~ /(nologin|false)$/ {print $1, $7}'   # can log in
getent passwd | sort -t: -k3,3n | tail -1                           # highest UID
```

UID ranges (Debian/Ubuntu, see `/etc/login.defs`): **0** root, **1-999**
system/service accounts, **1000-60000** humans, **65534** `nobody`.

## 3. `compgen`: quick lists from bash

```bash
compgen -u                # all usernames (via getent)
compgen -g                # all group names
compgen -u | sort         # sorted
compgen -g | wc -l        # how many groups
compgen -u k              # usernames starting with k
```

`compgen -u` is the same as `getent passwd | cut -d: -f1`, and shorter to
type.

## 4. `id`, `groups`, `whoami`

```bash
whoami             # your username
id                 # uid=1000(student) gid=1000(student) groups=1000(student),27(sudo)
id kate            # the same for kate
id -u kate         # UID only
id -g kate         # primary GID only
id -gn kate        # primary group NAME
id -G kate         # all GIDs
id -nG kate        # all group names, space-separated
groups kate        # kate : kate e11devs e11ops
```

`id` combines the **primary** group (from passwd) with the **supplementary**
groups (from group), so it answers "which groups is X in?" completely.

### Primary-group members are not in /etc/group

`getent group e11ops` lists only **supplementary** members. A user whose
**primary** GID is e11ops (field 4 of passwd) is a member too, but isn't
listed there. To get everyone:

```bash
gid=$(getent group e11ops | cut -d: -f3)
{ getent group e11ops | cut -d: -f4 | tr ',' '\n'
  getent passwd | awk -F: -v g="$gid" '$4 == g {print $1}'
} | grep -v '^$' | sort -u
lslogins -g e11ops                 # util-linux shortcut, shows both kinds
```

Note: group changes apply at the **next login**. A running shell keeps its
old groups (`newgrp` or logging in again fixes that).

## 5. Account status and password ageing

```bash
sudo passwd -S kate      # kate P 2024-05-01 0 90 7 -1
                         # P = usable password, L = locked, NP = no password
sudo chage -l kate       # readable ageing: last change, expires, max/min days
sudo getent shadow kate  # raw shadow line
lslogins kate            # one-page summary: UID, groups, shell, last login, password status
lslogins -u              # table of all human users (+ root)
```

A locked account has `!` in front of its hash in `/etc/shadow`.

## 6. Who is logged in, who was

```bash
who              # who is logged in now (terminal, time, from where)
w                # who, plus what they are running and the load average
users            # just the names
last             # login history (from /var/log/wtmp)
last -n 20 kate  # kate's last 20 logins
lastb            # FAILED logins (root, /var/log/btmp)
lastlog          # each user's most recent login
```

Containers usually have no login records, so `who` and `last` print little
here. On a real server they are the first commands of an incident review.

## 7. Admin rights

```bash
getent group sudo        # Debian/Ubuntu admin group (wheel on RHEL/Fedora)
sudo -l                  # what am I allowed to run with sudo?
sudo -l -U kate          # what may kate run? (root)
sudo cat /etc/sudoers
sudo ls /etc/sudoers.d/  # drop-in rules: check these too in an audit
```

## 8. Change the login shell and repair accounts

### Valid shells: `/etc/shells`

`/etc/shells` is the list of permitted login shells. `chsh` refuses a
shell that is not in it (root can override with a warning).

```bash
cat /etc/shells                 # all valid login shells
grep -v '^#' /etc/shells        # without comment lines
chsh -l                         # same list (util-linux chsh only; Ubuntu chsh has no -l)
```

When you install a new shell, the package adds it to `/etc/shells`:

```bash
sudo apt install zsh            # adds /bin/zsh and /usr/bin/zsh to /etc/shells
command -v zsh                  # full path of the shell, use this in chsh
```

### Change the login shell: `chsh` and `usermod -s`

```bash
chsh -s /usr/bin/zsh            # your own shell (asks for YOUR password)
sudo chsh -s /usr/bin/zsh kate  # shell of a different user
sudo usermod -s /bin/bash kate  # same change, with usermod
getent passwd kate | cut -d: -f7   # check: field 7
```

The change applies at the **next login**. `$SHELL` in the current session
still shows the old shell. To use the new shell now, start it: `exec zsh`.

| Shell | Use |
|---|---|
| `/bin/bash`, `/usr/bin/zsh`, `/bin/dash`, `/usr/bin/fish` | interactive login |
| `/usr/sbin/nologin` | no login, prints "This account is currently not available" |
| `/bin/false` | no login, no message |

### Change the full name and other GECOS fields: `chfn`

```bash
chfn                                  # your own fields, interactive
sudo chfn -f "Kate Karlsson" kate     # full name
sudo chfn -r "Room 5" -w 555-0199 kate   # room, work phone
sudo usermod -c "Kate Karlsson" kate  # replaces ALL of field 5
```

### Repair: the shell does not exist

Symptom: the login stops at once, or `su - kate` shows
`su: failed to execute /bin/zsh: No such file or directory`. Usually the
shell package was removed, or the path has a typo.

```bash
getent passwd kate | cut -d: -f7          # which shell is set?
ls -l /bin/zsh                            # does it exist?

# find all accounts whose shell is missing
getent passwd | while IFS=: read -r user _ _ _ _ _ shell; do
    [[ -x $shell ]] || echo "$user  $shell"
done

sudo usermod -s /bin/bash kate            # repair: set a shell that exists
sudo su -s /bin/bash - kate               # or log in with a different shell, one time
```

Caution: if YOUR shell is broken, you cannot open a terminal to repair it.
Before you change your own shell, keep a second root session open.
Then use `sudo` from that session, or a recovery console, to set a good
shell.

### Repair: the home directory is missing

Symptom: `Could not chdir to home directory /home/kate`, and the session
starts in `/`. The cause is usually `useradd` without `-m`.

```bash
getent passwd kate | cut -d: -f6          # where must the home be?
sudo mkhomedir_helper kate 0027           # makes it from /etc/skel; 0027 = umask, gives mode 750

# or by hand
sudo cp -rT /etc/skel /home/kate          # -T: copy the contents, also dot files
sudo chown -R kate:kate /home/kate        # the user must own it
sudo chmod 750 /home/kate                 # others: no access
```

Note: `cp -r /etc/skel/* /home/kate` does not copy dot files such as
`.bashrc`, because `*` does not match them.

### Repair: the home directory is in the wrong place

```bash
sudo usermod -d /data/kate -m kate        # set the new path and move the files
sudo usermod -d /data/kate kate           # set the path only (the files are already there)
```

### Repair: a user lost a group, or `sudo` stopped working

`usermod -G` without `-a` replaces all supplementary groups. If an admin
loses `sudo`, use a different admin account, `su -` (root password) or
a recovery console:

```bash
su -                                      # root shell, needs the root password
usermod -aG sudo alex                     # put the group back
```

### Check the account files: `pwck`, `grpck`, `vipw`

```bash
sudo pwck -r      # read-only check of /etc/passwd and /etc/shadow (missing homes, bad lines)
sudo grpck -r     # same check for /etc/group and /etc/gshadow
sudo vipw         # edit /etc/passwd with a lock (vipw -s: /etc/shadow)
sudo vigr         # edit /etc/group with a lock
```

Caution: do not edit `/etc/passwd` with a normal editor while users log in
or change passwords. `vipw` and `vigr` lock the file and prevent damage.

## Cheat sheet

**Look up**

| Command | Does |
|---|---|
| `getent passwd [user]` | user accounts |
| `getent group [grp]` | groups |
| `getent shadow [user]` | password info (root) |
| `getent hosts name` | resolve host |
| `getent services ssh` | port of a service |
| exit code `2` | key not found |
| `compgen -u` / `-g` | all user / group names |

**Who am I**

| Command | Does |
|---|---|
| `id` | uid, gid, groups |
| `id -u` / `-g` | uid / gid number |
| `id -gn` / `-nG` | group name / all group names |
| `groups` | my groups |
| `whoami` | my name |
| `sudo -l [-U user]` | what sudo allows |

**Filter `/etc/passwd`**

| Command | Does |
|---|---|
| `cut -d: -f1,3,5,6,7` | name, uid, comment, home, shell |
| `awk -F: '$3>=1000 && $3<65534'` | regular users |
| `awk -F: '$7 ~ /nologin/'` | accounts that cannot log in |
| `getent group sudo` | members of sudo |

**Accounts and logins**

| Command | Does |
|---|---|
| `passwd -S user` | password status |
| `chage -l user` | password ageing |
| `lslogins [-u] [-g grp] [user]` | account overview |
| `who` / `w` | logged in now |
| `last` | login history |
| `lastlog` | last login per user |

**Change and repair**

| Command | Does |
|---|---|
| `cat /etc/shells` | valid login shells |
| `chsh -s SHELL [user]` | change login shell |
| `usermod -s SHELL user` | same, with usermod |
| `chfn -f "Name" user` | change full name |
| `mkhomedir_helper user 0027` | make a missing home from `/etc/skel`, mode 750 |
| `cp -rT /etc/skel DIR` | copy skel, also dot files |
| `usermod -d DIR -m user` | move home directory |
| `pwck -r` / `grpck -r` | check account files |
| `vipw` / `vigr` | edit passwd / group with a lock |
