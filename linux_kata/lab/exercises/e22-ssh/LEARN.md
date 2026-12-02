# Learn: SSH in depth

SSH gives you an encrypted shell on another machine, but also file
copies, tunnels, jump hosts and agent forwarding. On servers it is
*the* way in, so its configuration is also security-critical.

---

## 1. Connecting

```bash
ssh deploy@app01                      # user@host
ssh -p 2222 deploy@app01              # other port
ssh app01 uptime                      # run one command, print the output, disconnect
ssh app01 'df -h | grep /srv'         # quote so the pipe runs REMOTELY
ssh app01 "echo $HOME"                # double quotes: YOUR shell expands $HOME first
ssh app01 'echo $HOME'                # single quotes: the remote shell expands it
ssh -t app01 sudo systemctl restart nginx   # -t: a terminal, needed for sudo password prompts, top, vim
ssh -v app01                          # debug: which keys are tried, why auth fails (-vvv for more)
exit   # or Ctrl+D. A hung session: press Enter, then ~.
```

Environment on the server side: `$SSH_CONNECTION` (client IP, client
port, server IP, server port), `$SSH_CLIENT`, `$SSH_TTY`.

## 2. Host keys and `known_hosts`

The **server** has a key pair too (`/etc/ssh/ssh_host_*_key`). At the
first connection, ssh shows its fingerprint and asks you to confirm it.
Then it stores the key in `~/.ssh/known_hosts`. If the key changes
later, you get the big **`REMOTE HOST IDENTIFICATION HAS CHANGED`**
warning. That means a reinstalled server, or someone in the middle.

```bash
ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub   # fingerprint, on the server
ssh-keygen -lF app01                               # fingerprint you stored for app01
ssh-keygen -R app01                                # remove the old entry (after a legitimate reinstall)
ssh-keyscan -t ed25519 app01 >> ~/.ssh/known_hosts # fetch a host key (automation; verify it!)
ssh -o StrictHostKeyChecking=accept-new app01      # accept new hosts, still refuse changed ones
```

## 3. Key-based login

Passwords can be guessed and phished. Keys can't. You keep the
**private** key, and the server gets the **public** key in
`~/.ssh/authorized_keys`.

```bash
ssh-keygen -t ed25519 -C 'alice@laptop'          # → ~/.ssh/id_ed25519 (private) + .pub (public)
ssh-keygen -t rsa -b 4096                        # if something old can't do ed25519
ssh-keygen -p -f ~/.ssh/id_ed25519               # change/add the passphrase
ssh-keygen -y -f ~/.ssh/id_ed25519               # print the public key from the private one
ssh-copy-id deploy@app01                         # append your .pub to deploy's authorized_keys
ssh-copy-id -i ~/.ssh/other_key.pub deploy@app01
```

Without `ssh-copy-id`:

```bash
cat ~/.ssh/id_ed25519.pub | ssh deploy@app01 'umask 077; mkdir -p ~/.ssh; cat >> ~/.ssh/authorized_keys'
```

**Permissions matter**. sshd ignores keys if they are too open:

| Path | Mode |
|---|---|
| `~` (home) | not group/world-writable (755 or 750) |
| `~/.ssh/` | `700` |
| `~/.ssh/authorized_keys` | `600` |
| `~/.ssh/id_*` (private) | `600` |
| `~/.ssh/config` | `600` (or 644) |

`ssh -v` says `Offering public key ... ` and then the server log says
`Authentication refused: bad ownership or modes`. Check with `sudo
journalctl -u ssh`.

`authorized_keys` options in front of a key restrict what it may do:

```
from="10.0.0.0/8",command="/usr/local/bin/backup-only",no-port-forwarding,no-pty ssh-ed25519 AAAA... backup@nas
```

## 4. ssh-agent: type the passphrase once

A private key should have a passphrase. The **agent** holds the
unlocked key in memory:

```bash
eval "$(ssh-agent)"          # start an agent for this shell (desktops usually run one already)
ssh-add                      # add the default keys (asks for the passphrase once)
ssh-add ~/.ssh/work_key      # a specific key
ssh-add -t 1h ~/.ssh/key     # forget it after an hour
ssh-add -l                   # loaded keys
ssh-add -D                   # remove all
ssh -A bastion               # agent forwarding: use your local keys from bastion (only on hosts you trust!)
```

## 5. The client config: `~/.ssh/config`

Stop typing long command lines:

```
# defaults for every host (put specific hosts ABOVE this, first match wins)
Host app
    HostName app01               # real name or IP
    User deploy
    Port 22
    IdentityFile ~/.ssh/id_ed25519
    IdentitiesOnly yes           # only offer this key

Host db-*                        # wildcards
    User postgres
    ProxyJump bastion            # hop through a jump host

Host bastion
    HostName bastion.example.com
    User alice

Host *
    ServerAliveInterval 30       # keep idle connections alive (NAT, firewalls)
    AddKeysToAgent yes
```

```bash
ssh app                     # = ssh -i ~/.ssh/id_ed25519 deploy@app01
ssh -G app                  # the settings ssh would use (great for debugging the config)
scp file app:               # aliases work for scp, rsync, sftp and git too
```

**First match wins** for each option, so specific `Host` blocks go before
`Host *`. System-wide defaults live in `/etc/ssh/ssh_config`.

## 6. Copying files

```bash
scp report.pdf app:                  # into deploy's home
scp report.pdf app:/tmp/             # into a directory
scp app:/var/log/app.log .           # from the server
scp -r dir/ app:backup/              # recursive
scp -P 2222 f host:                  # port: capital P for scp!
rsync -avz dir/ app:backup/dir/      # better for big or repeated copies: only changes, resumable
rsync -avz --delete -e 'ssh -p 2222' dir/ host:dir/
sftp app                             # interactive: ls, cd, get, put
sshfs app:/srv /mnt/app              # mount a remote directory (FUSE)
```

## 7. Tunnels (port forwarding)

**Local forward** `-L`: a port on **your** machine leads to a target as
seen **from the server**. Use it to reach things that only listen on the
server's localhost or in its private network.

```bash
ssh -L 9300:localhost:8300 app          # localhost:9300 here → app01's own localhost:8300
ssh -L 5432:db.internal:5432 bastion    # localhost:5432 here → db.internal:5432, via bastion
ssh -f -N -L 9300:localhost:8300 app    # -N: no remote command, -f: go to background
curl localhost:9300
```

**Remote forward** `-R`: a port on the **server** leads back to
something on your side (show a local dev server to someone, or reach a
machine behind NAT):

```bash
ssh -R 8080:localhost:3000 app          # app01:8080 → your localhost:3000
```

**Dynamic** `-D`: a SOCKS proxy, so your browser surfs from the server's
network:

```bash
ssh -D 1080 bastion                     # then a SOCKS5 proxy: localhost:1080
curl --socks5-hostname localhost:1080 http://intranet/
```

**Jump hosts**: `ssh -J bastion app01` (or `ProxyJump` in the config)
connects to app01 *through* bastion, end-to-end encrypted.

Find and close background tunnels: `pgrep -af 'ssh .*-L'`, then `kill PID`.

## 8. The server: `sshd`

Config: `/etc/ssh/sshd_config`, and on modern distributions
`/etc/ssh/sshd_config.d/*.conf`, included at the **top** of it. Because
the **first value wins** in sshd_config, your drop-ins override the
defaults below them.

```
# /etc/ssh/sshd_config.d/90-hardening.conf
PermitRootLogin no               # or prohibit-password: root only with keys
PasswordAuthentication no        # keys only (make sure your key works FIRST)
KbdInteractiveAuthentication no
PubkeyAuthentication yes
MaxAuthTries 3
AllowUsers alice deploy          # or AllowGroups sshusers
LoginGraceTime 30
X11Forwarding no
AllowTcpForwarding no            # if users must not tunnel
ClientAliveInterval 300
ClientAliveCountMax 2
Port 22
```

```bash
sudo sshd -t                     # syntax check: silent = OK. ALWAYS before a restart
sudo sshd -T                     # the effective config (all options, lower case)
sudo sshd -T | grep -iE 'permitrootlogin|passwordauth'
sudo systemctl restart ssh       # Debian/Ubuntu: ssh; RHEL: sshd
sudo systemctl reload ssh        # re-read config; existing sessions stay
sudo journalctl -u ssh -f        # watch logins and failures
```

Ubuntu ≥ 22.10 starts sshd through `ssh.socket`. To change the port there,
change the socket too (`systemctl edit ssh.socket`).

**Lock-out safety**: keep one session open, change the config, run `sshd
-t`, restart, and test with a **new** connection. Only then close the old
session.

Against brute force: keys only, `fail2ban` (bans IPs after N failures),
firewall rules, or a VPN/bastion in front.

## Cheat sheet

**Client**

| Command | Does |
|---|---|
| `ssh user@host 'cmd'` | remote command |
| `ssh -t host cmd` | with terminal |
| `ssh -v` | debug |
| `ssh -G alias` | effective client config |
| `ssh -J jump host` | via jump host |
| `~/.ssh/config` | Host, HostName, User, Port, IdentityFile, ProxyJump |

**Keys**

| Command | Does |
|---|---|
| `ssh-keygen -t ed25519 -C c` | new key pair |
| `ssh-copy-id user@host` | install public key |
| `ssh-keygen -p -f key` | change passphrase |
| `ssh-keygen -lf key.pub` | fingerprint |
| `ssh-keygen -R host` | forget host key |
| `eval "$(ssh-agent)"`, `ssh-add`, `ssh-add -l` | agent |

**Copy and tunnels**

| Command | Does |
|---|---|
| `scp f host:dir/` / `scp -r` / `-P port` | copy |
| `rsync -avz src/ host:dst/` | sync |
| `ssh -L lport:target:tport host` | local forward |
| `ssh -R rport:target:tport host` | remote forward |
| `ssh -D 1080 host` | SOCKS proxy |
| `-f -N` | background, no shell |

**Server**

| Command | Does |
|---|---|
| `/etc/ssh/sshd_config.d/*.conf` | drop-ins (first value wins) |
| `sshd -t` / `sshd -T` | check / effective config |
| `systemctl restart ssh` | apply |
| `journalctl -u ssh` | logins and failures |
