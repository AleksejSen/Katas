# Hints: security audit

1. `grep -r` searches recursively. `-l` prints only file names.
   `--include='*.conf'` limits which files are searched.
2. `sed -i 's/^debug=true$/debug=false/'`. Anchor with `^` and `$` so
   `debug_toolbar=true` doesn't match. Feed it the file list from
   `grep -rl ... --include='*.conf'` (`xargs`, or `find -exec`).
   Try it **without** `-i` first to preview the output.
3. `find /etc/app -type f -mtime -1` (or `-mmin -1440`), then `sort`.
4. `find /usr/local /opt -perm -4000 -type f` (or `-perm -u+s`).
   Then `chmod u-s FILE`. Hidden directories start with a dot, and `find`
   searches them too.
5. `find /opt/legacy -nouser`. Then `chown root:root` via `-exec`.
6. `/etc/passwd`, field 7 is the shell. `awk -F:` with a condition.
