# Hints: account lookups

1. `compgen -u | sort`, or `getent passwd | cut -d: -f1 | sort`.
2. `compgen -g | wc -l`
3. `id -u kate`
4. `id -nG kate | tr ' ' '\n' | sort`
5. `getent group e11devs | cut -d: -f4`
6. `getent group` misses users whose **primary** group is e11ops. Look for
   e11ops's GID in field 4 of `getent passwd`, or use `lslogins -g e11ops`.
7. `getent passwd leo | cut -d: -f6,7`
8. awk on field 3.
9. awk with two conditions, then `wc -l`.
10. `getent passwd 990`
11. `awk -F: '$7 ~ /(nologin|false)$/'`, then count.
12. `getent group sudo | cut -d: -f4`
13. `sudo passwd -S nina`. The second field is the letter.
14. Field 5. It may contain extra comma-separated parts: keep the first one.
15. `sudo chage -l kate` ("Maximum number of days")
16. `getent services ssh`. Keep only the number before `/tcp`.
17. `id -G` prints numbers, `id -nG` names.
18. `sudo -l -U leo` lists leo's rules. The command is at the end of the
    rule line.
19. `/etc/shells`. Remove the lines that start with `#`.
20. Loop over `getent passwd`. Test field 7 with `[[ -x $shell ]]`.
21. `grep dash /etc/shells` shows the path. Then do
    `sudo chsh -s /usr/bin/dash mia`. Check with `getent passwd mia`.
22. `chsh` or `usermod -s`, as root.
23. Copy `/etc/skel` with `cp -rT`, then `chown -R` and `chmod 750` (or
    700). Or use `mkhomedir_helper omar 0027`: without the umask argument,
    others can read the home.
24. `sudo chfn -f "Omar Olsson" omar`, or `usermod -c`.
