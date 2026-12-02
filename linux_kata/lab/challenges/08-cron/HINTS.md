# Hints: cron

- `sudo systemctl enable --now cron`, then `systemctl status cron` / `pgrep -a cron`.
- `crontab -e` edits your crontab. Format: `minute hour day-of-month month day-of-week command`.
- Weekdays: day-of-week `1-5`. Every 5 minutes: `*/5` in the minute field.
- Files in `/etc/cron.d/` have an **extra field**: the user, between the
  schedule and the command.
- Append output and errors: `>> /var/log/healthcheck.log 2>&1`.
- Another user's crontab: `sudo crontab -l -u appsvc` and `sudo crontab -e -u appsvc`.
- Remove one line without an editor:
  `sudo crontab -l -u appsvc | grep -v PATTERN | sudo crontab -u appsvc -`
- Hidden files start with a dot: `ls -la /etc/cron.d/`.
- Search every cron location at once:
  `sudo grep -r 'http' /etc/cron* /var/spool/cron/crontabs/`
