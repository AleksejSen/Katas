# Hints: sudoers, ACLs, umask, attributes, capabilities

1. `sudo visudo -f /etc/sudoers.d/ops`. The format is
   `WHO WHERE=(AS_WHOM) [NOPASSWD:] COMMANDS`. A group starts with `%`.
   Test with `sudo -l -U alice`. visudo creates the file `440`; with
   `tee` you must `chmod 440` yourself.
2. `bob ALL=(www-data) ALL`. Test: `sudo -l -U bob`.
3. `sudo -l -U carol`
4. `less` (and `vi`, `more`, `man`, `find`, ...) can run commands: in
   less, type `!sh`. Edit `/etc/sudoers.d/legacy` with
   `sudo visudo -f /etc/sudoers.d/legacy`.
5. `setfacl -m u:bob:rx DIR`, `setfacl -m u:bob:r FILES`, and the
   default ACL: `setfacl -d -m u:bob:r DIR` (or `rx`). `getfacl DIR`
   shows them. `-R` does it recursively.
   Careful with `sudo setfacl ... /srv/e23/reports/*.txt`: the `*` is
   expanded by **your** shell, before sudo runs, and you can't read that
   directory. Use `-R` with `rX` instead.
6. `getfacl /srv/e23/acl-mask.txt`. Look at the `#effective:` comment and
   the `mask::` line.
7. umask bits are **removed** from 666 (files) / 777 (directories). Which
   bits must go so that 777 → 750? Add `umask NNN` to `~/.bashrc`.
8. `lsattr FILE`. `chattr -X` removes attribute X.
9. `chattr +a`. Test: `echo x | sudo tee -a` works, `sudo tee` (overwrite)
   doesn't.
10. `ping` needs raw sockets: `cap_net_raw`. `sudo setcap cap_net_raw+ep
    FILE`. Compare with `getcap /usr/bin/ping`.
11. `getcap -r /usr 2>/dev/null`, then just the first column, sorted.
12. `find /usr/local -perm -4000`. Then `chmod u-s`. Why it's dangerous:
    `find` has `-exec`.
13. `setfacl -x` removes one entry, `setfacl -b` removes all of them
    (and the mask).
14. `chgrp`, then the **setgid** bit on the directory: `chmod g+s`. `ls -ld`
    shows an `s` in the group's `x` position.
