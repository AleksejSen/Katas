# Learn: managing users and groups

Every process and every file on Linux belongs to a **user** and a **group**.
Managing accounts is one of the most common admin jobs: onboarding people,
creating service accounts for applications, and removing access when someone
leaves.

---

## 1. Where account data lives

| File           | Contents                                       | Readable by |
|----------------|------------------------------------------------|-------------|
| `/etc/passwd`  | one line per user: name, UID, GID, home, shell | everyone    |
| `/etc/shadow`  | password hashes and password ageing            | root only   |
| `/etc/group`   | one line per group and its extra members       | everyone    |
| `/etc/gshadow` | group passwords (rarely used)                  | root only   |

### /etc/passwd format

```
alice:x:1001:1001:Alice Andersson:/home/alice:/bin/bash
│     │ │    │    │               │           └─ login shell
│     │ │    │    │               └─ home directory
│     │ │    │    └─ comment / full name (GECOS field)
│     │ │    └─ primary group ID (GID)
│     │ └─ user ID (UID)
│     └─ "x" = password is stored in /etc/shadow
└─ username
```

UID 0 is `root`. UIDs below 1000 are usually **system accounts** (services
such as `www-data` and `nobody`). Human users start at 1000.

### /etc/group format

```
developers:x:1002:alice,bob
│          │ │    └─ supplementary members (comma separated)
│          │ └─ GID
│          └─ password placeholder
└─ group name
```

A user's **primary group** is the GID in `/etc/passwd`. New files get this
group. **Supplementary groups** are the extra ones listed in `/etc/group`.

### /etc/shadow format

```
alice:$y$j9T$...:0:0:99999:7:::
│     │          │ │ │     └─ warn N days before expiry
│     │          │ │ └─ max days before a change is required
│     │          │ └─ min days between changes
│     │          └─ day of last change (0 = must change at next login)
│     └─ hash ("!" in front = locked, "*" or "!" alone = no password login)
└─ username
```

---

## 2. Looking things up

Prefer `getent` over `cat /etc/passwd`. It also queries network directories
(LDAP, AD), which you'll meet on real servers.

### About yourself

```bash
whoami                 # who am I?
id                     # my UID, GID and all groups
groups                 # my group names
```

### Users

```bash
getent passwd                        # every account, full lines
getent passwd | cut -d: -f1          # just the usernames
compgen -u                           # same, bash built-in
getent passwd | awk -F: '$3 >= 1000 && $3 < 65534 {print $1}'   # only "human" users
getent passwd | awk -F: '$3 < 1000 {print $1}'                  # only system accounts
getent passwd | awk -F: '$7 !~ /nologin|false/ {print $1, $7}'  # users who can log in
getent passwd | awk -F: '$3 == 0 {print $1}'                    # every UID 0 (should be only root!)
lslogins -u                          # table of root + human users: UID, last login, ...

getent passwd alice    # alice's passwd line
getent passwd 1001     # look up by UID
id alice               # alice's UID, GID and all groups
id -u alice            # just the UID
id -gn alice           # just the primary group name
id -nG alice           # all group names
groups alice           # same idea, different format
lslogins alice         # everything about alice in one readable list
ls -ld /home/alice     # does the home directory exist, who owns it?
```

### Groups

```bash
getent group                         # every group, full lines
getent group | cut -d: -f1           # just the group names
compgen -g                           # same, bash built-in
getent group | awk -F: '$3 >= 1000 {print $1, $3}'   # groups created by an admin

getent group ops       # the ops line: name, GID, supplementary members
getent group 1002      # look up by GID
getent group ops | cut -d: -f4       # just the members, comma separated
getent group sudo      # who has admin rights? (wheel on RHEL)
```

⚠ `getent group ops` only lists **supplementary** members. A user whose
**primary** group is `ops` is not shown there. To find those too:

```bash
gid=$(getent group ops | cut -d: -f3)
getent passwd | awk -F: -v gid="$gid" '$4 == gid {print $1}'   # primary members
lslogins -g ops                      # both kinds in one go
```

### Passwords and logins

```bash
sudo getent shadow alice             # needs root
sudo passwd -S alice                 # P / L / NP status for one user
sudo passwd -Sa                      # status for every account
sudo chage -l alice                  # password ageing and expiry
sudo awk -F: '$2 ~ /^!/ {print $1}' /etc/shadow   # locked accounts
sudo awk -F: '$2 == "" {print $1}' /etc/shadow    # accounts with NO password ⚠

who / w                # who is logged in right now
last                   # recent logins
last alice             # alice's logins
lastlog                # last login of every account
```

---

## 3. Creating groups

```bash
sudo groupadd developers           # next free GID
sudo groupadd -g 3000 ops          # choose the GID
sudo groupadd -r appsvc            # system group (low GID)
```

## 4. Creating users: `useradd`

`useradd` is the low-level tool found on every distro. **Its defaults are
minimal.** Without `-m` it creates **no home directory**, and on some distros
the shell is `/bin/sh`.

| Option | Meaning |
|--------|---------|
| `-m` | create the home directory (copies `/etc/skel` into it) |
| `-d /path` | use a custom home directory path |
| `-s /bin/bash` | login shell |
| `-c "Full Name"` | comment / GECOS |
| `-g group` | **primary** group (must exist) |
| `-G g1,g2` | **supplementary** groups, comma separated, no spaces |
| `-u 1500` | choose the UID |
| `-r` | system account (low UID, no ageing) |
| `-e 2025-12-31` | account expiry date |

```bash
# typical human user
sudo useradd -m -s /bin/bash -c "Alice Andersson" -G developers alice

# service account: no home, cannot log in
sudo useradd -r -s /usr/sbin/nologin -d /opt/myapp myapp
```

### `adduser` (Debian/Ubuntu)

`adduser` is a friendly interactive wrapper. It creates the home directory and
asks for a password. Good for typing by hand, but in scripts and in exams use
`useradd`, which behaves the same on every distro.

```bash
sudo adduser dave              # interactive
sudo adduser dave developers   # Debian: add an existing user to a group
```

---

## 5. Passwords

```bash
sudo passwd alice                       # set interactively
echo 'alice:S3cret!' | sudo chpasswd    # scriptable, no prompt
passwd                                  # change your own password

sudo passwd -e alice        # expire now: must change at next login
sudo chage -d 0 alice       # same thing
sudo chage -l alice         # show the ageing info
sudo chage -M 90 alice      # must change every 90 days
sudo chage -E 2025-06-30 alice   # account expires on this date
sudo passwd -S alice        # status: P = password, L = locked, NP = none
```

---

## 6. Modifying users: `usermod`

```bash
sudo usermod -aG ops carol         # ADD carol to ops (keep other groups)
sudo usermod -G ops carol          # ⚠ REPLACE all supplementary groups with ops
sudo usermod -s /bin/zsh alice     # change shell
sudo usermod -c "New Name" alice   # change comment
sudo usermod -l alice2 alice       # rename login
sudo usermod -d /data/alice -m alice   # move home directory
sudo usermod -g developers alice   # change primary group
```

> **The classic mistake:** `usermod -G` without `-a`. The user silently drops
> out of every group not in the list, and that can include `sudo`, which
> locks the admin out. Always use **`-aG`**.

Other ways to manage group membership:

```bash
sudo gpasswd -a carol ops      # add a member
sudo gpasswd -d carol ops      # remove a member
```

Group changes only apply to **new** login sessions. Existing shells keep their
old groups. Log out and back in, or run `newgrp ops` / `su - carol`.

---

## 7. Locking and disabling accounts

Different ways to stop someone logging in, from gentlest to strongest:

```bash
sudo usermod -L contractor     # lock the password (puts ! in front of the hash)
sudo passwd -l contractor      # same thing
sudo usermod -U contractor     # unlock (or passwd -u)

sudo usermod -s /usr/sbin/nologin contractor   # no interactive shell at all
sudo usermod -e 1 contractor   # expire the account (blocks SSH keys too)
sudo usermod -e "" contractor  # remove the expiry again
```

⚠ A locked **password** does not stop SSH **key** logins. To fully block a
user, also expire the account or set the shell to `nologin`.

Check the result:

```bash
sudo passwd -S contractor
# contractor L 01/15/2024 0 99999 7 -1
#            └─ L = locked, P = usable password, NP = no password
```

---

## 8. Deleting users and groups

```bash
sudo userdel olduser         # removes the account, KEEPS /home/olduser
sudo userdel -r olduser      # also removes the home directory and mail spool
sudo groupdel legacy         # remove a group (fails if it's someone's primary group)
```

Before deleting someone on a real server, check what they own:

```bash
sudo find / -user olduser 2>/dev/null      # files owned by the user
sudo crontab -l -u olduser                 # scheduled jobs
ps -u olduser                              # running processes
sudo pkill -u olduser                      # stop them
```

After you delete the account, any remaining files show a bare number instead
of a name in `ls -l`. Find them later with `find / -nouser`.

---

## 9. sudo

On Ubuntu/Debian, members of the `sudo` group may run any command as root.
On RHEL/Fedora the group is called `wheel`.

```bash
sudo usermod -aG sudo bob     # make bob an admin
sudo -l -U bob                # what may bob run?
sudo -u alice whoami          # run a command as alice
sudo -i                       # root login shell
su - alice                    # switch to alice (needs her password, or root)
```

For fine-grained rules, add a file in `/etc/sudoers.d/` and **always** edit it
with `visudo -f /etc/sudoers.d/name`. visudo checks the syntax before saving,
so a typo can't break sudo for everyone.

```
# /etc/sudoers.d/deploy: deploy may restart nginx without a password
deploy ALL=(root) NOPASSWD: /usr/bin/systemctl restart nginx
```

---

## 10. Cheat sheet

| Task | Command |
|------|---------|
| create group | `groupadd NAME` |
| create user + home + bash | `useradd -m -s /bin/bash NAME` |
| user with extra groups | `useradd -m -G g1,g2 NAME` |
| add user to group | `usermod -aG GROUP USER` |
| remove user from group | `gpasswd -d USER GROUP` |
| set password | `passwd USER` / `echo 'u:p' \| chpasswd` |
| force password change | `passwd -e USER` / `chage -d 0 USER` |
| lock / unlock | `usermod -L USER` / `usermod -U USER` |
| delete user + home | `userdel -r USER` |
| delete group | `groupdel GROUP` |
| list all users | `getent passwd \| cut -d: -f1` / `compgen -u` |
| list all groups | `getent group \| cut -d: -f1` / `compgen -g` |
| members of a group | `getent group G` (+ primary members: `lslogins -g G`) |
| groups of a user | `id -nG USER` / `groups USER` |
| inspect | `id USER`, `getent passwd USER`, `getent group G`, `passwd -S USER` |
