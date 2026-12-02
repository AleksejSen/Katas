# Hints: archives

1. `tar -cf project.tar project/`
2. `tar -czf project.tar.gz --exclude='project/logs' --exclude='*.tmp' project/`
3. `-J` is xz.
4. `tar -tzf received.tar.gz`
5. `mkdir restore`, then `tar -xzf received.tar.gz -C restore etc/app/app.conf`.
   The member name must match the listing exactly.
6. `mkdir full && tar -xzf received.tar.gz -C full`
7. `-O` sends extracted data to stdout.
8. `gzip -k`
9. `zgrep -c`
10. `gzip -t a.tar.gz` (or `tar -tzf`). Check the exit code / the error.
11. `zip -r`
12. `unzip -Z1 bundle.zip | sort`
13. `unzip bundle.zip '*.csv' -d csv/`. The files keep their paths inside `csv/`.
14. `tar -rf`. This doesn't work on compressed archives.
15. `-f -` means stdout (when creating) or stdin (when extracting):
    `tar -cf - project | (cd mirror && tar -xf -)`. Create `mirror/` first.
16. `tar -df site-backup.tar` (`-d` = `--diff`, `--compare`). It prints one
    line per difference.
