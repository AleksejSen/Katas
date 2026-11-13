# Hints: ports

- `sudo ss -tlnp`: **t**cp, **l**istening, **n**umeric, **p**rocess. `-u` for UDP.
- The local address column shows `127.0.0.1:PORT` (localhost only) or
  `0.0.0.0:PORT` / `*:PORT` (all interfaces).
- Extract port numbers: `awk '{print $4}'`, then `awk -F: '{print $NF}'`
  (or `rev | cut -d: -f1 | rev`). Sort with `sort -n`.
- `sudo lsof -i :31337` and `sudo fuser 31337/tcp` also find the PID.
- `ps -o user=,comm=,args= -p PID` shows who and what.
- The name can lie, but `/proc/PID/cmdline` and `ps -o args` show the real
  file path. For an interpreted script the exe is the interpreter
  (`/usr/bin/python3`), so look at the arguments.
- `curl -s http://localhost:8080/` prints the HTML. The secret is in a comment.
