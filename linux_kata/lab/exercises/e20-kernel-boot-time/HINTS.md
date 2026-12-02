# Hints: kernel, boot and time

1. `uname -r`
2. `cat /proc/cmdline`, then `tr ' ' '\n'` and `grep` / `sed -n 's/^root=//p'`.
3. `lsmod | grep '^bridge '`: the second column.
4. `sysctl -n KEY1 KEY2` prints just the values.
5. `grep -c ^processor /proc/cpuinfo` (compare with `nproc`).
6. One `key = value` per line. `sudo tee` it. Keys are the `sysctl -a`
   names, which are also the paths under `/proc/sys` with `.` instead of `/`.
7. `systemctl get-default`
8. `systemd-analyze blame | head`
9. `nano ~/practice/e20/grub`, or two `sed -i` commands. Keep the quotes:
   `GRUB_CMDLINE_LINUX="console=ttyS0,115200 net.ifnames=0"`.
10. Debian/Ubuntu have a wrapper script for `grub-mkconfig -o /boot/grub/grub.cfg`.
11. On RHEL the tools are called `grub2-*` and the file is in `/boot/grub2/`.
12. `systemd.unit=` plus a target name.
13. `sudo timedatectl set-timezone ZONE`. `timedatectl list-timezones | grep Stock`.
14. `TZ=Europe/Stockholm date +%z` (works for any zone, without changing the
    machine), or just `date +%z` after task 13.
15. `date -u -d @1700000000 '+%F %T'`
16. `TZ=America/New_York date -d '2025-07-01 12:00 UTC' '+%F %H:%M'`. `-d`
    understands a time zone inside the string, and `TZ` sets the output zone.
17. The file needs one line: `server ADDRESS iburst`. Then
    `sudo chronyc reload sources` and `chronyc -n sources`.
18. `date -d` understands relative parts: `date -d '2028-03-01 -1 day' +%F`.
19. `date -d 2000-01-01 +%A`. Put `LC_ALL=C` in front if your locale is not
    English.
