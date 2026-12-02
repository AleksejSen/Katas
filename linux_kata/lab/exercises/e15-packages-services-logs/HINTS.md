# Hints: packages, services and logs

1. `dpkg -l | grep -c '^ii'`
2. `dpkg -S /usr/bin/curl` prints `curl: /usr/bin/curl`. Keep the part before the `:`.
3. `dpkg-query -W -f='${Version}\n' bash`
4. `dpkg -L cron | grep '^/usr/sbin/'`
5. `sudo apt update` first, because the package lists are empty in a fresh
   container. Then `sudo apt install -y figlet`.
6. `sudo systemctl start cron`, then `systemctl status cron`.
7. `sudo grep -c 'Failed password' /var/log/kata-auth.log`
8. `grep -oE 'from [0-9.]+'`, then the top-N pattern. Save only the IP.
9. `zcat -f /var/log/kata-shop/app.log* | grep -c ERROR`. Plain `cat` would
   miss the `.gz` file, and `grep` on a .gz sees binary.
10. Read the files oldest-first: `zcat -f app.log.2.gz app.log.1 app.log`,
    then `grep -m1 ERROR`.
11. A block `/var/log/kata-shop/*.log { ... }` with the directives `daily`,
    `rotate 7`, `compress`, `missingok`, `notifempty`. Write it with
    `sudo tee` or `sudo nano`.
12-15. `systemctl enable`, `systemctl restart`, `journalctl -u ... -f`,
    `systemctl --failed`.
16. `apt-mark hold PACKAGE`; `apt-mark showhold` lists held packages.
17. `logger -t TAG -p FACILITY.LEVEL "message"`. Find it with
    `journalctl -t backup` (add `-p err` to filter by priority).
