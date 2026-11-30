# Learn: looking up users, groups and other system databases

Challenge 01's guide (`kata learn 1`) shows how to **change** accounts.
This one is about **reading** them quickly and correctly.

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
