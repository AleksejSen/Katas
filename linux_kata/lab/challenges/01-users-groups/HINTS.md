# Hints: users and groups

1. Groups: `groupadd <name>`.
2. `useradd` does **not** create a home directory unless you pass `-m`.
   Look at `-s` (shell), `-c` (comment) and `-G` (extra groups).
3. You can give `-G` a comma-separated list: `-G group1,group2,group3`.
4. `usermod -G ops carol` **replaces** carol's groups. You want to *append*.
5. `userdel` has a flag that removes the home directory too.
6. Locking: look at `usermod -L` or `passwd -l`. Verify with `passwd -S`.
7. `groupdel`.
8. `chpasswd` reads `user:password` from stdin. `passwd -e` or `chage -d 0`
   expires a password.

Verify as you go:

```bash
id alice
getent passwd alice
getent group developers
sudo passwd -S contractor
```
