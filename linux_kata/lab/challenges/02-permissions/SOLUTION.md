# Solution: permissions

```bash
# 1. shared folder with setgid
sudo chown root:webteam /srv/shared
sudo chmod 2770 /srv/shared             # or: chmod u=rwx,g=rwxs,o= /srv/shared
ls -ld /srv/shared                      # drwxrws--- root webteam

# 2. uploads
sudo chown -R www-data:www-data /srv/app/uploads

# 3. secrets
sudo chmod 600 /srv/app/config/secrets.env

# 4. deploy script
sudo chmod 750 /srv/app/bin/deploy.sh

# 5. world-writable files: look first, then fix
sudo find /srv/app -type f -perm -o+w                   # list them
sudo find /srv/app -type f -perm -o+w | wc -l > ~/answers/02-world-writable.txt
sudo find /srv/app -type f -perm -o+w -exec chmod o-w {} +
sudo find /srv/app -perm -o+w                           # should print nothing

# 6. sticky temp directory
sudo chmod 1777 /srv/app/tmp                            # drwxrwxrwt
```

Why symbolic `o-w` and not e.g. `chmod 644`? The files had different modes
(`666`, `777`, `646`). A fixed number would break the executable `app.js` and
change bits you were told to keep. Symbolic mode only touches the bit you name.

Count **before** fixing. Afterwards the `find` matches nothing.
