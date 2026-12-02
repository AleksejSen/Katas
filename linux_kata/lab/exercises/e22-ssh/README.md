# SSH: keys, config, tunnels and a hardened server

**Scenario:** you get access to a new application server, `app01`. Set up
key-based login, a short alias in your SSH config, reach a dashboard that
only listens on app01's localhost through an SSH tunnel, copy a file over,
and harden the SSH server of **this** machine.

Practice files: `~/practice/e22/` · Answers: `~/answers/e22/`

`app01` (`192.168.88.2`) is a second host simulated with a network
namespace. It runs its own sshd. The account there is **`deploy`**,
password **`deploy123`**.

---

## Keys

1. Create an **ed25519** key pair at the default location
   (`~/.ssh/id_ed25519`) with the comment `student@kata`. An empty
   passphrase is fine for this exercise.
2. Install your **public** key for `deploy` on `app01` (this is the last
   time you type deploy's password).
3. Log in to `deploy@app01` **without a password** and save the value of
   the variable `$SSH_CONNECTION` **on app01** → `q3`. Tip: you can run a
   command remotely without opening a shell.

## Client config

4. In `~/.ssh/config`, create a host alias **`app`**, so that `ssh app`
   connects to `app01` as `deploy` with your new key (`IdentityFile`).

## Tunnels and copying

5. app01 runs a dashboard on **its own** `127.0.0.1:8300`, which is not
   reachable from here (try `curl 192.168.88.2:8300`). Open a **local port
   forward** from port **9300** on this machine to app01's `localhost:8300`,
   then fetch `http://localhost:9300/` → `q5`.
6. Copy `~/practice/e22/notes.txt` into deploy's home directory on app01.
10. Mirror the directory `~/practice/e22/site/` to `site/` in deploy's
    home on app01 with **rsync** over ssh (use the `app` alias). app01
    already has an old copy with a file you deleted locally: the mirror
    must **delete** it there too. Try a **dry run** first.
11. You lost `~/.ssh/id_ed25519.pub`. **Recreate** the public key from the
    private key into `~/.ssh/recovered.pub`.

## The server side

7. Harden the SSH server of **this** machine (not app01) with a **drop-in**
   `/etc/ssh/sshd_config.d/90-kata.conf`:
   - no root login
   - no password authentication (keys only)
   - at most 3 authentication attempts per connection
   - only the users `student` and `deploy` may log in

   Validate the config, and apply it with a reload/restart of the `ssh`
   service.
8. The first time you connected, ssh asked you to confirm app01's host key
   **fingerprint**. Look it up on the server side (app01 uses
   `/etc/ssh/ssh_host_ed25519_key`) and save just the `SHA256:...` part → `q8`.
9. Your key would normally have a **passphrase**. Which command adds your
   key to the running `ssh-agent`, so you only type the passphrase once
   per session? → `q9`.

When you are done: `kata check e22`. Stuck? `kata hint e22`.
