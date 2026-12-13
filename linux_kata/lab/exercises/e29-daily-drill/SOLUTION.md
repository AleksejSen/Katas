# Solution: daily drill

The data changes at each start. Thus the solution finds each value with a
command. It does not use fixed values. Some tasks are interactive (`less`,
`tail -f`, `ssh-copy-id`, `vim`, `crontab -e`). For these tasks, a comment
shows the interactive command, and the next line does the same work
without a prompt.

```bash
cd ~/practice/e29
A=~/answers/e29
L=/var/log/kata-web

# 1. Files and navigation
mkdir -p work/{src,docs,backup}
cp -a project work/src/project
ln -s src/project work/current              # the target is relative to the link's directory
ls -A project | grep '^\.' > $A/q4           # ls -a shows hidden files; -A hides . and ..

# 2. Viewing files
wc -l < $L/access.log > $A/q5
tail -n 20 $L/access.log > $A/q6
sed -n '50,60p' $L/access.log > $A/q7       # or: head -n 60 ... | tail -n 11
cat -A config/app.conf | grep -n '\^M\$$' | cut -d: -f1 > $A/q8   # cat -A shows \r as ^M
diff -u config/site.conf config/site.conf.new > $A/q83   # exit status 1: the files are different
patch --dry-run config/site.conf < $A/q83                # test first
patch config/site.conf < $A/q83                          # q84

# 3. find
find project -type f -size +1M > $A/q9
find project -name '*.log' -mtime +30 > $A/q10
find project -type f -printf '%T@ %p\n' | sort -n | tail -n 1 | cut -d' ' -f2 > $A/q11
find project -type f -empty -delete
find project -name '*.conf' -exec cp {} work/backup/ \;     # or: -exec cp -t work/backup/ {} +

# 4. grep
grep -c ERROR logs/app.log > $A/q14
grep -i timeout logs/app.log > $A/q15
grep -rl db_password project > $A/q16
grep -A2 FATAL logs/app.log > $A/q17
grep -oE '[[:alnum:]._-]+@[[:alnum:].-]+' logs/app.log | sort -u > $A/q18
grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' data/firewall.log | sort -u > $A/q80   # "version 2.4.1" does not match
grep BLOCK data/firewall.log | grep -oE 'SRC=[0-9.]+' | cut -d= -f2 | sort | uniq -c | sort -rn | head -n 3 > $A/q81
grep -cwF 10.0.0.4 data/firewall.log > $A/q82    # -w: 10.0.0.40 does not match; -F: the dots are not "any character"

# 5. Columns, sorting and counting
tail -n +2 data/sales.csv | cut -d, -f2 | sort -u | tr a-z A-Z > $A/q19
cut -d' ' -f1 $L/access.log | sort | uniq -c | sort -rn | head -n 5 > $A/q20
tail -n +2 data/sales.csv | sort -t, -k4,4nr | head -n 3 > $A/q21
grep ' down$' data/inventory.txt | tee $A/q22
tail -n +2 data/sales.csv | cut -d, -f4 | paste -sd+ | bc > $A/q85
tail -n +2 data/sales.csv | cut -d, -f1 | sort | uniq -u > $A/q86
(head -n 1 data/sales.csv; tail -n +2 data/sales.csv | sort -t, -k2,2 -k4,4nr) > $A/q87
cut -d, -f1 --complement data/sales.csv > $A/q88     # or: cut -d, -f2-

# 6. sed
sed -e '/^#/d' -e '/^$/d' config/app.conf > $A/q23
sed -i.bak 's/localhost/db.internal/g' config/app.conf
sed -nE 's/^[0-9-]+ ([0-9:]+) ERROR \[[a-z]+\] (.*)$/\1 \2/p' logs/app.log > $A/q25

# 7. awk
tail -n +2 data/sales.csv | awk -F, '{s[$2] += $4 * $5} END {for (r in s) print r, s[r]}' | sort > $A/q26
awk '{s += $10} END {print s}' $L/access.log > $A/q27
# or: cut -d' ' -f10 $L/access.log | paste -sd+ | bc > $A/q27
awk '$9 == 500 {print $1, $7}' $L/access.log > $A/q28

# 8. Pipes and redirection
bin/report.sh > $A/q29 2> $A/q29.err
bin/report.sh > $A/q30 2>&1                  # or: &> $A/q30
bin/report.sh 2>&1 >/dev/null | wc -l > $A/q31   # the order of redirections is important

# 9. Archives
tar -czf work/backup/project.tar.gz --exclude='*.log' project
tar -tzf archives/release.tar.gz > $A/q33
tar -xzf archives/release.tar.gz -C work release/VERSION
cat work/release/VERSION > $A/q34
(cd project && zip -qr ../work/docs.zip docs)   # or: zip -r work/docs.zip project/docs

# 10. Users, groups and permissions
sudo groupadd webdev
sudo useradd -m -s /bin/bash -G webdev maria
# sudo passwd maria                          # interactive
echo 'maria:Secret-2026' | sudo chpasswd
sudo chage -M 90 maria
sudo usermod -aG webdev,adm tom             # -a: add. Without -a, tom loses other groups
sudo userdel -r intern29
sudo usermod -L contractor                   # or: sudo passwd -l contractor
sudo mkdir -p /srv/webshare
sudo chown maria:webdev /srv/webshare
sudo chmod 2770 /srv/webshare                # or: chmod u=rwx,g=rwxs,o= /srv/webshare
chmod 750 project/bin/deploy.sh              # or: chmod u=rwx,g=rx,o= project/bin/deploy.sh

# 11. Processes and the system
ps -eo pid,rss,comm --sort=-rss | head -n 3  # the first line under the header is kata-leak
ps -eo pid= --sort=-rss | head -n 1 | tr -d ' ' > $A/q43
sudo kill "$(cat $A/q43)"                    # it runs as e29svc, so sudo is necessary
du -sh project/* | sort -rh > $A/q45
nproc > $A/q46

# 12. Services and logs
sudo systemctl enable kata-e29-api           # not "enable --now": the service runs already
sudo journalctl -u kata-e29-api -p err -o cat | wc -l > $A/q48
sudo journalctl -u kata-e29-api -p crit -o cat | tail -n 1 > $A/q49
zgrep -c '" 404 ' $L/access.log.2.gz > $A/q50          # or: zcat ... | awk '$9 == 404' | wc -l
zcat -f $L/access.log* | cut -d' ' -f1 | sort | uniq -c | sort -rn | head -n 1 | awk '{print $2}' > $A/q51
grep -c '^2026/12/08 10:' $L/error.log > $A/q52
# tail -f $L/live.log                        # interactive: wait for DEPLOY-CODE, then Ctrl+C
timeout 15 tail -f $L/live.log | grep -m1 -o 'DEPLOY-CODE=.*' | cut -d= -f2 > $A/q53

# 13. Network
ip -br addr | grep -o '192\.168\.29\.[0-9]*/[0-9]*' > $A/q54
ip route show default | awk '{print $3}' > $A/q55
ping -c 3 web02 | grep 'packet loss' > $A/q56
PORT=$(sudo ss -tlnp | awk '/kata-api/ {split($4, a, ":"); print a[2]}')
echo "$PORT" > $A/q57
sudo lsof -t -i TCP:$PORT -s TCP:LISTEN > $A/q58      # -t: only the PID
curl -s http://127.0.0.1:$PORT/status > $A/q59
curl -sI http://127.0.0.1:$PORT/status | grep -i '^x-kata-token' | cut -d' ' -f2 | tr -d '\r' > $A/q60
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:$PORT/admin > $A/q61
curl -s -d 'version=2.4.1' http://127.0.0.1:$PORT/deploy > $A/q62
sudo ss -tnp state established dst 192.168.29.2     # the process column shows "kata-sync"
sudo ss -tnp state established dst 192.168.29.2 | grep -o '"[^"]*"' | tr -d '"' > $A/q63
ss -tn state established dst 192.168.29.2 | awk 'NR > 1 {n = split($4, a, ":"); print a[n]}' | grep -vx 22 | head -n 1 > $A/q64
for p in 22 80 443 8080 "$(cat $A/q64)"; do
    nc -z -w 1 web02 "$p" && echo "$p"
done > $A/q65

# 14. SSH, scp and rsync
ssh-keygen -t ed25519 -C student@e29 -f ~/.ssh/id_ed25519 -N ''
ssh-copy-id ops@web02                        # type the password ops123 (and "yes" for the host key)
cat >> ~/.ssh/config <<'EOF'
Host web
    HostName web02
    User ops
    IdentityFile ~/.ssh/id_ed25519
EOF
chmod 600 ~/.ssh/config
ssh web 'echo $SSH_CONNECTION' > $A/q69     # single quotes: the remote shell expands the variable
scp web:logs/app-web02.log work/
scp work/backup/project.tar.gz web:uploads/
rsync -av --delete --dry-run project/docs/ web:docs/     # look at the list first
rsync -av --delete project/docs/ web:docs/
sudo tee /etc/ssh/sshd_config.d/90-e29.conf <<'EOF'
PermitRootLogin no
PasswordAuthentication no
X11Forwarding no
EOF
sudo sshd -t && sudo systemctl restart ssh   # sshd -T shows the values that sshd uses

# 15. vim
# vim config/vim-me.conf
#   /debug<Enter>  then  cw... or:  :s/true/false/
#   /legacy<Enter> dd
#   :%s#http://#https://#g
#   G o max_conn = 200 <Esc>
#   :wq
vim -es -c '%s/^debug = true$/debug = false/' -c 'g/legacy_mode/d' \
    -c '%s#http://#https://#g' -c 'call append("$", "max_conn = 200")' -c 'wq' config/vim-me.conf

# 16. cron
# crontab -e, then add the two lines below
( crontab -l 2>/dev/null
  echo '30 2 * * * ~/practice/e29/work/backup.sh ~/practice/e29/project >> ~/practice/e29/work/backup.log 2>&1'
  echo '*/15 8-17 * * 1-5 ~/practice/e29/bin/healthcheck.sh'
) | crontab -

# 17. Bash scripts and loops
cat > work/backup.sh <<'EOF'
#!/bin/bash
if [[ $# -ne 1 ]]; then
    echo "usage: backup.sh DIR" >&2
    exit 2
fi
if [[ ! -d $1 ]]; then
    echo "no such directory: $1" >&2
    exit 1
fi
dir=$(realpath "$1")
name=$(basename "$dir")
out=~/practice/e29/work/backup/$name-$(date +%F).tar.gz
tar -czf "$out" -C "$(dirname "$dir")" "$name"
echo "$out"
EOF
chmod +x work/backup.sh

for f in inbox/*.txt; do
    mv -- "$f" "${f%.txt}.md"                # the quotes keep names with spaces together
done

cat > work/hostcheck.sh <<'EOF'
#!/bin/bash
while read -r name addr; do
    [[ -z $name || $name == \#* ]] && continue
    if ping -c 1 -W 1 "$addr" &>/dev/null; then
        echo "$name up"
    else
        echo "$name down"
    fi
done < "$1"
EOF
chmod +x work/hostcheck.sh
work/hostcheck.sh data/hosts.txt
```

Then: `kata check e29`.
