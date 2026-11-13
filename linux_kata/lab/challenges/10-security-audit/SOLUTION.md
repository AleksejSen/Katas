# Solution: security audit

```bash
# 1. plaintext password (exclude the .example templates)
grep -rn 'db_password=' /etc/app
grep -rl --include='*.conf' 'db_password=' /etc/app > ~/answers/10-password-file.txt

# 3. recent changes FIRST (sed -i will update mtimes)
find /etc/app -type f -mtime -1 | sort > ~/answers/10-recent.txt
#    precise alternative: find /etc/app -type f -mmin -1440

# 2. fix debug in all .conf files (not .conf.example)
grep -rl --include='*.conf' '^debug=true$' /etc/app                 # preview which files
grep -rl --include='*.conf' '^debug=true$' /etc/app \
    | sudo xargs sed -i 's/^debug=true$/debug=false/'
grep -rn 'debug' /etc/app --include='*.conf'                         # verify

# 4. rogue SUID binary
sudo find /usr/local /opt -type f -perm -4000 -ls
sudo find /usr/local /opt -type f -perm -4000 > ~/answers/10-suid.txt
sudo chmod u-s "$(cat ~/answers/10-suid.txt)"
ls -l "$(cat ~/answers/10-suid.txt)"

# 5. orphaned files
find /opt/legacy -nouser -ls
find /opt/legacy -nouser | wc -l > ~/answers/10-nouser.txt
sudo find /opt/legacy \( -nouser -o -nogroup \) -exec chown root:root {} +

# 6. bash users
awk -F: '$7 == "/bin/bash" {print $1}' /etc/passwd | sort > ~/answers/10-bash-users.txt
#    or: grep ':/bin/bash$' /etc/passwd | cut -d: -f1 | sort
```

Why is a SUID `find` dangerous? `find . -exec /bin/sh -p \;` starts a shell
that keeps root's effective UID. https://gtfobins.github.io lists hundreds
of binaries that can be abused like this.
