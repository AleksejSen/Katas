# Hints: handy utilities

1. `basename PATH SUFFIX` removes the suffix too.
2. `dirname`
3. `realpath` (or `readlink -f`)
4. `mktemp` creates a file. Which option makes it a directory?
5. `patch -p1 < fix.patch`. `-p1` strips the `a/` and `b/` in front of
   the file names. `patch --dry-run` tests first.
6. `diff -u app.conf.orig app.conf`, then `grep -c` for lines starting with
   `+` or `-` but not `+++`/`---`: `'^[-+][^-+]'`.
7. `split -l 1000 big.log part_`
8. `dd if=firmware.bin bs=1 skip=512 count=15 status=none`
9. `base64 -d`
10. `xxd -p -l 4 mystery.bin`, or `od -An -tx1 -N4` and remove the spaces.
11. `numfmt --to=iec < sizes.txt`
12. `iconv -f latin1 -t utf-8 IN > OUT`
13. `envsubst` replaces **all** variables it knows, and empty ones too.
    Give it a list: `envsubst '${APP_PORT} ${APP_HOST}'`. Set the variables
    for that one command: `APP_PORT=8080 APP_HOST=... envsubst ... < in > out`.
14. `timeout 2 kata-forever; echo $?`
15. `sha256sum photos/*`, then sort by hash: `sort`, and
    `uniq -w64 --all-repeated=separate` (compare only the 64 hash
    characters). Then `awk '{print $2}'` and `basename`.
16. Five time fields for "every 5 minutes", then
    `flock -n /var/lock/backup.lock /usr/local/bin/backup.sh`.
    `-n`: give up at once if the lock is taken.
17. `numfmt --from=iec < limits.txt`. (`--from=si` would use 1000, not 1024.)
