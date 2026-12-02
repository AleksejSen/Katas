# Hints: handy utilities

1. `basename PATH SUFFIX` removes the suffix too.
2. `dirname`
3. `realpath` (or `readlink -f`)
4. `mktemp` creates a file. Which option makes it a directory?
5. `patch -p1 < fix.patch`. `-p1` strips the `a/` and `b/` in front of
   the file names. `patch --dry-run` tests first.
6. `diff -u app.conf.orig app.conf`, then `grep -c` for lines starting with
   `+` or `-` but not `+++`/`---`: `'^[-+][^-+]'`.
7. `cmp a.bin b.bin`
8. `comm -23 FILE1 FILE2`: `-2` hides the lines only in file 2, `-3`
   hides the lines in both.
9. `split -l 1000 big.log part_`
10. `dd if=firmware.bin bs=1 skip=512 count=15 status=none`
11. `base64 -d`
12. `xxd -p -l 4 mystery.bin`, or `od -An -tx1 -N4` and remove the spaces.
13. `numfmt --to=iec < sizes.txt`
14. `iconv -f latin1 -t utf-8 IN > OUT`
15. `envsubst` replaces **all** variables it knows, and empty ones too.
    Give it a list: `envsubst '${APP_PORT} ${APP_HOST}'`. Set the variables
    for that one command: `APP_PORT=8080 APP_HOST=... envsubst ... < in > out`.
16. `timeout 2 kata-forever; echo $?`
17. `sha256sum photos/*`, then sort by hash: `sort`, and
    `uniq -w64 --all-repeated=separate` (compare only the 64 hash
    characters). Then `awk '{print $2}'` and `basename`.
18. Five time fields for "every 5 minutes", then
    `flock -n /var/lock/backup.lock /usr/local/bin/backup.sh`.
    `-n`: give up at once if the lock is taken.
19. `diff -r` compares directories recursively, `-q` only says *that*
    files differ.
20. `numfmt --from=iec < limits.txt`. (`--from=si` would use 1000, not 1024.)
