# Hints: permissions

- `chown user:group path` changes both at once. `-R` = recursive.
- `rwx` = 4+2+1 = 7, `r-x` = 5, `rw-` = 6, `---` = 0.
- The "new files inherit the directory's group" bit is **setgid** (`g+s`, octal `2000`).
- The "only the owner may delete their file" bit is **sticky** (`+t`, octal `1000`).
- A 4-digit mode puts the special bits first: `2770`, `1777`.
- Find world-writable files: `find /srv/app -perm -o+w` (or `-perm -0002`).
- Remove only one bit with symbolic mode: `chmod o-w file`.
- `find ... -exec chmod o-w {} +` fixes every match in one go.
- `stat -c '%a %U:%G %n' path` shows octal mode, owner and name. Use it to verify.
