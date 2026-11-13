# Hints: disk full

- `sudo lsof +L1` lists open files with a link count below 1, i.e. **deleted**
  files that are still open. `sudo lsof | grep deleted` also works.
- `ls -l /proc/PID/fd` shows each open file descriptor as a symlink.
  A deleted one looks like `3 -> /var/log/app/debug.log (deleted)`.
- Through `/proc/PID/fd/N` you can still reach the file's data.
  `truncate -s 0 /proc/PID/fd/N` or `: > /proc/PID/fd/N` empties it.
  (Needs root: `sudo sh -c ': > /proc/PID/fd/N'` or `sudo truncate ...`.)
- Count files: `find DIR -type f | wc -l`.
- `rm DIR/*/*` with thousands of files can fail with "Argument list too long".
  `find ... -delete` doesn't have that problem.
- "Older than 2 days": `-mtime +2`.
