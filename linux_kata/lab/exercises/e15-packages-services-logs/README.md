# Packages, services and logs

**Scenario:** routine admin work. Find out what's installed and which
package a file belongs to, install a tool, make sure a service runs, dig
through current and rotated logs after a break-in attempt, and set up log
rotation for a new application.

Practice files: logs in `/var/log/kata-shop/` and `/var/log/kata-auth.log` ·
Answers: `~/answers/e15/`

Installing a package needs internet access from the lab container.

---

## Packages

1. How many packages are **installed**? → `q1`.
2. Which **package** owns the file `/usr/bin/curl`? Just the package name → `q2`.
3. The installed **version** of the package `bash` → `q3`.
4. Which files did the package `cron` install under `/usr/sbin/`? → `q4`.
5. **Install** the package `figlet`. Then run `figlet hello`.
16. **Hold** `figlet`, so that upgrades leave it at its current version.

## Services

6. Make sure the **cron** service is **running** (`systemctl`, see LEARN).
   e17 goes much deeper into systemd.

## Logs

`/var/log/kata-auth.log` belongs to root and the `adm` group, so you need
`sudo` to read it.

7. How many `Failed password` lines are in `/var/log/kata-auth.log`? → `q7`.
8. Which **IP address** has the most failed passwords? → `q8`.
9. `/var/log/kata-shop/` holds the current `app.log` and the rotated
   `app.log.1` and `app.log.2.gz`. How many `ERROR` lines are there in
   **all three together**? → `q9`.
10. Save the **oldest** `ERROR` line (the first one in time) → `q10`.
    The highest rotation number is the oldest file.
11. Create `/etc/logrotate.d/kata-shop` so that `/var/log/kata-shop/*.log`
    is rotated **daily**, keeps **7** old copies, **compresses** them, and
    doesn't complain if the log is **missing** or **empty**. Test it with
    `sudo logrotate -d /etc/logrotate.d/kata-shop`.
17. Your backup script must write to the system log. Send the message
    `backup FAILED` with the **tag** `backup` and the **priority**
    `user.err` with one command, then find it again with `journalctl`.

## systemd quiz

Write the full command for each item (as you would type it on a systemd
server, with `sudo` where needed).

12. Make `nginx` **start automatically at boot** → `q12`.
13. **Restart** `nginx` → `q13`.
14. Show **only the logs of the `ssh` unit**, as they arrive (follow) → `q14`.
15. List all **failed** units → `q15`.

When you are done: `kata check e15`. Stuck? `kata hint e15`.
