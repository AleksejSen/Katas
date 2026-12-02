# Hints: journalctl and dmesg

1. `-u UNIT` plus `-p err` (= err and everything more severe). `-o cat`
   prints just the messages, and `wc -l` counts them. Add `-q` so the
   "-- No entries --"/hint lines don't count.
2. The same filter, then `grep -oE 'invoice [0-9]+'`, `awk '{print $2}'`,
   `sort -u`.
3. `systemctl status kata-billing` (`status=...`) or
   `systemctl show -p ExecMainStatus --value kata-billing`.
4. `-t IDENTIFIER`, `-n 2`, `-o cat`.
5. `-o verbose` or `-o json-pretty` shows every field of an entry. Combine
   with `-p err`. `-o json | jq -r .BACKUP_TARGET` extracts the field.
   You can also filter on a field: `journalctl BACKUP_TARGET=nas-01`.
6. `logger -t TAG -p user.warning 'text'`, or
   `echo 'text' | systemd-cat -t TAG -p warning`.
7. `sudo mkdir -p /etc/systemd/journald.conf.d`, then a file such as
   `size.conf` with a `[Journal]` section and `SystemMaxUse=100M`.
   `sudo systemctl restart systemd-journald`.
8. `journalctl --disk-usage`
9. `dmesg -F FILE --level=err`. `-x` shows facility and level for every
   line.
10. Look for `Out of memory: Killed process`.
11. `grep 'I/O error'`: the device name is after `dev`.
12. `grep -c 'Link is Down'`
13. `dmesg` has a "wait for new messages" flag and a "human time" flag.
    `journalctl` can do it too, with `-k`.
14. `journalctl -g PATTERN` (`--grep`) searches the message text.
    Combine it with `-u kata-billing -o cat`.
15. `systemd-cat -t TAG COMMAND` runs the command with its stdout and
    stderr connected to the journal.
16. One more line under `[Journal]` in the same drop-in, then
    `sudo systemctl restart systemd-journald`.
