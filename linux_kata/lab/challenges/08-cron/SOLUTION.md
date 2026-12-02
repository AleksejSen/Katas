# Solution: cron

```bash
# 1. start cron (now and at boot)
sudo systemctl enable --now cron
pgrep -a cron

# 2 + 3. student's crontab (non-interactive version of `crontab -e`)
( crontab -l 2>/dev/null
  echo '30 2 * * * /opt/scripts/backup.sh'
  echo '0 8 * * 1-5 /opt/scripts/report.sh'
) | crontab -
crontab -l

# 4. system cron file: note the "root" user field
echo '*/5 * * * * root /opt/scripts/healthcheck.sh >> /var/log/healthcheck.log 2>&1' \
    | sudo tee /etc/cron.d/healthcheck
sudo chmod 644 /etc/cron.d/healthcheck

# 5. find all user crontabs, inspect appsvc, remove one line
sudo ls -la /var/spool/cron/crontabs/
sudo crontab -l -u appsvc
sudo crontab -l -u appsvc | grep -v '198.51.100.66' | sudo crontab -u appsvc -
sudo crontab -l -u appsvc

# 6 + 7. hunt in the system cron directories (-a shows dot-files)
ls -la /etc/cron.d/ /etc/cron.hourly/ /etc/cron.daily/
sudo grep -rnE 'curl|wget|http' /etc/crontab /etc/cron.d/ /etc/cron.*/ /var/spool/cron/ 2>/dev/null
echo /etc/cron.d/.syslog-update > ~/answers/08-cron-file.txt
grep -oE '[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+' /etc/cron.d/.syslog-update | sort -u > ~/answers/08-attacker-ip.txt
sudo rm /etc/cron.d/.syslog-update
```

Interactive alternative for 2/3/5: `crontab -e` (or `sudo crontab -e -u appsvc`),
edit in the editor, save and quit. cron installs the new table when you save.
