# Solution: packages, services and logs

```bash
A=~/answers/e15

dpkg -l | grep -c '^ii'                                 > $A/q1
dpkg -S /usr/bin/curl | cut -d: -f1                     > $A/q2
dpkg-query -W -f='${Version}\n' bash                    > $A/q3
dpkg -L cron | grep '^/usr/sbin/'                       > $A/q4
sudo apt-get update -qq && sudo apt-get install -y -qq figlet >/dev/null   # 5
figlet hello
sudo apt-mark hold figlet                               # 16
apt-mark showhold

sudo systemctl start cron                               # 6
systemctl status cron

sudo grep -c 'Failed password' /var/log/kata-auth.log  > $A/q7
sudo grep 'Failed password' /var/log/kata-auth.log | grep -oE 'from [0-9.]+' \
    | awk '{print $2}' | sort | uniq -c | sort -rn | head -n 1 | awk '{print $2}' > $A/q8

cd /var/log/kata-shop
zcat -f app.log* | grep -c ERROR                        > $A/q9
zcat -f app.log.2.gz app.log.1 app.log | grep -m1 ERROR > $A/q10

sudo tee /etc/logrotate.d/kata-shop > /dev/null <<'EOF'
/var/log/kata-shop/*.log {
    daily
    rotate 7
    compress
    missingok
    notifempty
}
EOF
sudo logrotate -d /etc/logrotate.d/kata-shop
logger -t backup -p user.err "backup FAILED"            # 17
journalctl -t backup -p err --since "5 min ago"

echo 'sudo systemctl enable nginx'   > $A/q12
echo 'sudo systemctl restart nginx'  > $A/q13
echo 'journalctl -u ssh -f'          > $A/q14
echo 'systemctl --failed'            > $A/q15
```
