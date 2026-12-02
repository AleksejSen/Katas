# Solution: SSH

```bash
A=~/answers/e22

ssh-keygen -t ed25519 -C 'student@kata' -N '' -f ~/.ssh/id_ed25519      # 1 (-N '': no passphrase)

# 2: interactive (password deploy123): ssh-copy-id deploy@app01
#    non-interactive equivalent, for the record:
ssh-keyscan -t ed25519 app01 >> ~/.ssh/known_hosts 2>/dev/null
cat ~/.ssh/id_ed25519.pub | sudo -u deploy sh -c 'umask 077; mkdir -p ~/.ssh; cat >> ~/.ssh/authorized_keys'

ssh deploy@app01 'echo $SSH_CONNECTION' > $A/q3                          # 3

cat >> ~/.ssh/config <<'CFG'                                               # 4
Host app
    HostName app01
    User deploy
    IdentityFile ~/.ssh/id_ed25519
CFG
chmod 600 ~/.ssh/config
ssh -G app | grep -E '^(hostname|user|identityfile) '
ssh app hostname

ssh -f -N -L 9300:localhost:8300 app                                      # 5
curl -s localhost:9300/ > $A/q5

scp ~/practice/e22/notes.txt app:                                         # 6
rsync -avn --delete ~/practice/e22/site/ app:site/                        # 10: dry run
rsync -av  --delete ~/practice/e22/site/ app:site/
ssh-keygen -y -f ~/.ssh/id_ed25519 > ~/.ssh/recovered.pub                 # 11

sudo tee /etc/ssh/sshd_config.d/90-kata.conf > /dev/null <<'CONF'         # 7
PermitRootLogin no
PasswordAuthentication no
MaxAuthTries 3
AllowUsers student deploy
CONF
sudo sshd -t && sudo systemctl restart ssh
sudo sshd -T | grep -E '^(permitrootlogin|passwordauthentication|maxauthtries|allowusers) '

ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub | awk '{print $2}' > $A/q8   # 8
ssh-keygen -lF app01                                                      # the same, from known_hosts

echo 'ssh-add ~/.ssh/id_ed25519' > $A/q9                                  # 9
```

Before you restart sshd on a real server with `PasswordAuthentication no`,
make sure your key login works, and **keep your current session open**
while you test a new login in a second terminal. A mistake then costs a
fix, not a trip to the data center.
