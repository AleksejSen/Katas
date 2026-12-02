# Hints: SSH

1. `ssh-keygen -t ed25519 -C 'student@kata'`. Press Enter at the questions.
2. `ssh-copy-id deploy@app01`. The first connection asks you to confirm
   the host key: type `yes`.
3. `ssh deploy@app01 'echo $SSH_CONNECTION'`. The single quotes stop
   *your* shell from expanding the variable, so app01's shell expands it.
4. ```
   Host app
       HostName app01
       User deploy
       IdentityFile ~/.ssh/id_ed25519
   ```
   `ssh -G app` prints the settings ssh would use. The file should be
   `chmod 600`.
5. `ssh -L LOCALPORT:TARGETHOST:TARGETPORT host`. TARGETHOST is resolved
   **on the remote side**, so `localhost` means app01 itself. `-N` = no
   shell, `-f` = go to the background. Then `curl -s localhost:9300/`.
6. `scp FILE app:` (the `:` with nothing after it = the home directory), or
   `rsync -av FILE app:`
7. Four directives: `PermitRootLogin`, `PasswordAuthentication`,
   `MaxAuthTries`, `AllowUsers`. Check with `sudo sshd -t` (silent = OK)
   and look at the effective config with `sudo sshd -T | grep -i allowusers`.
   Then `sudo systemctl restart ssh`.
8. `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub`. Compare it with
   `ssh-keygen -lF app01` (your known_hosts).
9. `eval "$(ssh-agent)"` starts an agent. The other command loads keys into it.
10. `rsync -av --delete SRC/ app:site/`. The trailing `/` on the source
    means "the contents of". `-n` (`--dry-run`) shows what would happen.
    rsync uses ssh by itself, so the `app` alias works.
11. `ssh-keygen -y -f PRIVATE_KEY` prints the public key.
