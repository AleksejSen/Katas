# Bash: arrays, printf, here-docs, expansions and I/O

**Scenario:** e26 gave you conditions, loops and functions. Real scripts
also need to **hold data** (arrays, maps), **format** it (`printf`),
**generate files** (here-documents), **take strings apart** (expansions,
`BASH_REMATCH`), **choose files** (globs), **control where output goes**
(file descriptors, `exec`), **run things in parallel** (`&`, `wait`) and
sometimes **drive a program that insists on a keyboard** (`expect`).

Practice files: `~/practice/e27/`. The scripts are there, empty and
executable. The checker runs each one with many inputs; run them yourself
the same way: `./table.sh hosts.csv`.

Same rules as e26: errors and usage on **stderr**; wrong arguments print
a line starting with `usage:` and exit **2**.

---

## Arrays and printf

1. **`topusers.sh FILE`** counts **failed** logins per user in a log with
   lines `TIMESTAMP USER ACTION` (see `auth.log`). Use an **associative
   array** (`declare -A`). Print one line per user with
   `printf '%-10s%5d\n'`, most failures first, ties by name:
   `alice         5`. No failures at all: `no failures`.
2. **`table.sh FILE`** prints the CSV `hosts.csv` (`host,cpus,mem_mb,role`
   with a header line, maybe blank lines, last line without a newline) as
   a table:
   ```
   HOST       CPUS   MEM_MB  ROLE
   web01         4     8192  web
   ...
   TOTAL        26    86016
   hosts (4): web01,web02,db01,cache01
   ```
   Formats: header `'%-10s %4s %8s  %s\n'`, rows `'%-10s %4d %8d  %s\n'`,
   total `'%-10s %4d %8d\n'`. Collect the host names in an **array**
   (`hosts+=(...)`) and join them with commas. Unreadable file:
   `error: cannot read FILE`, exit 1.

## Here-documents and expansions

3. **`mkconf.sh NAME PORT [ENV]`** prints an nginx config with a
   **here-document**. ENV defaults to `dev`. Missing NAME or PORT: let
   **`${1:?usage: ...}`** stop the script (bash prints the message, exit 1).
   PORT not a number: `usage:`, exit 2. `./mkconf.sh shop 8080 prod` prints
   exactly:
   ```
   # generated for shop (prod) - do not edit
   server {
       listen 8080;
       server_name shop.example.com;
       access_log /var/log/nginx/shop-prod.log;
       location / {
           proxy_set_header Host $host;
           proxy_pass http://127.0.0.1:9080;
       }
   }
   ```
   (`$host` is nginx's variable and must come out literally; the
   proxy port is PORT + 1000.)
4. **`url.sh URL`** splits an `http`/`https` URL with **`=~` and
   `BASH_REMATCH`** and prints `scheme=S host=H port=P path=PATH`.
   The host in **lower case**; no port: 80 for http, 443 for https; no path: `/`.
   `./url.sh https://example.com:8443/api/v1` →
   `scheme=https host=example.com port=8443 path=/api/v1`.
   Anything else (`ftp://...`, a port that isn't digits):
   `error: bad url: URL`, exit 2.

## Globs

5. **`count.sh DIR`** prints `logs=N other=N hidden=N`:
   - `logs`: `*.log` files **anywhere** below DIR (`globstar`, `**`),
     hidden files and directories not included
   - `other`: **regular files directly in DIR** that are **not** `*.log`
     and not hidden (`extglob`, `!(*.log)`)
   - `hidden`: entries directly in DIR whose name starts with a dot
     (not `.` and `..`)

   No `find`, `ls` or `wc`: globs into arrays, then `${#array[@]}`. An
   empty directory must give `logs=0 other=0 hidden=0` (`nullglob`).
   Try it on `logs-tree/`.

## Subshells, environment, source

6. **`lib.sh`** and **`app.sh`**. `lib.sh` is a library: it sets
   `VERSION=1.4` and defines a function `log LEVEL MESSAGE` that prints
   `[LEVEL] MESSAGE`. `app.sh`:
   - **sources** `lib.sh` from its own directory (it must work when run
     from any directory: `cd /tmp && ~/practice/e27/app.sh`)
   - sets `APP_ENV=prod` so that **child processes see it**, and
     `DB_PASS=s3cret` so that they **don't**
   - logs `lib 1.4 loaded` (using `$VERSION`)
   - runs `child.sh` (next to app.sh) with `LEVEL=debug` **for that one
     command only**
   - in a **subshell**, `cd /tmp` and log `in /tmp` (using `$PWD`)
   - logs `still in DIR` (`$PWD` again: the directory it was started from)
   - logs `LEVEL here: unset` (using `${LEVEL-unset}`)

   ```
   [INFO] lib 1.4 loaded
   APP_ENV=prod DB_PASS=unset LEVEL=debug
   [INFO] in /tmp
   [INFO] still in /home/student
   [INFO] LEVEL here: unset
   ```

## Pipes, process substitution, file descriptors

7. **`diffdirs.sh A B`** compares the **names** in two directories
   (hidden ones included): `only in A: NAME` lines (sorted), then
   `only in B: NAME` lines, then `in both: N`. Exit 0 if no name differs,
   1 otherwise. Use `comm` with **process substitution** `<(...)`: no
   temporary files. Try `release-1.0` and `release-1.1`.
8. **`safe-count.sh FILE PATTERN`** prints the number of lines that match,
   and the counting must stay a pipeline **`grep ... | wc -l`**. No match:
   print `0`, exit 0. But if **grep** fails (missing file, a directory):
   `error: cannot read FILE`, exit 2, no number. The pipeline's `$?` is
   `wc`'s, so find grep's status: **`PIPESTATUS`** (or `pipefail`).
9. **`runlog.sh LOG COMMAND [ARGS...]`** runs the command with **all**
   output of the script (stdout and stderr) **appended** to LOG, using
   **`exec` redirection** once at the top, not `>>` on every line. LOG gets:
   ```
   === start: COMMAND ARGS...
   ...output of the command...
   === end rc=N
   ```
   The terminal gets only one line, `COMMAND exited N (log: LOG)` (hint:
   keep a copy of the original stdout on fd 3). Exit with the command's
   status. LOG not writable: `error: cannot write LOG`, exit 2.

## Jobs, menus, recursion

10. **`parallel.sh HOST...`** runs `./probe.sh HOST` (takes 1 second, fails
    for names containing `down`) for **all hosts at the same time** (`&`),
    then prints `HOST up` / `HOST down` **in argument order** and
    `N/M up`. Exit 0 if all are up, else 1. Five hosts must take about one
    second, not five. Use **`wait PID`**.
11. **`menu.sh`** shows a **`select`** menu `start stop status quit`. A
    valid choice prints `-> ACTION`; `quit` ends the menu; a number not in
    the list prints `invalid choice`. After the menu (quit, or end of
    input with Ctrl-D) print `bye`.
12. **`tree.sh DIR`** lists DIR recursively, without `find`, `tree` or
    `ls -R`: a **recursive function**. Two spaces of indentation per level,
    directories with a trailing `/`, symlinks as `NAME -> TARGET` (not
    followed), hidden entries skipped, glob order. `./tree.sh site`:
    ```
    css/
      style.css
    current -> js
    index.html
    ...
    ```

## Automating an interactive program

13. **`unlock.exp USER PASS`** is an **`expect`** script that logs in to
    `./vault.sh` (try it by hand first). The vault asks for a username and
    a password, and **the first time only** asks you to accept the terms.
    Print **only** the line `TOKEN=...` and exit 0 (hide the dialogue:
    `log_user 0`). `Access denied`: exit 1. No arguments: `usage:` on
    stderr, exit 2. Handle the optional question with `exp_continue`.
    (`rm .vault-seen` to see the question again.)

## The subshell trap

14. **`tally.sh FILE`** reads FILE line by line with **`while read`** and
    counts the lines and the lines containing `ERROR`, in two shell
    variables. **After** the loop it prints `lines=N errors=N`. Try it
    first as `cat "$1" | while read -r line; do ...; done` and see why it
    prints `lines=0 errors=0`. Then fix it without a pipe into the loop.
    FILE not readable: `error: cannot read FILE`, exit 1. No argument:
    `usage:`, exit 2.

## Parameter expansion

Solve these two with **parameter expansion only**: no `basename`,
`dirname`, `sed`, `awk`, `cut`, `tr` or `expr`.

15. **`pathinfo.sh PATH...`** prints one line per PATH:
    `dir=D name=N base=B ext=E`.
    - One trailing slash is ignored (`docs/` is `docs`). PATH is never `/`.
    - `dir`: everything before the last `/`; `.` if there is no `/`;
      `/` for a path like `/etc`.
    - `name`: everything after the last `/`.
    - `ext`: after the **last** dot of the name, `base`: the name without
      `.ext`. A name with no dot, or whose only dot is its first character
      (`.bashrc`), has an empty `ext` and `base` = name.
    ```
    $ ./pathinfo.sh /var/log/nginx/access.log.1 backup.tar.gz ~/.bashrc docs/ /etc
    dir=/var/log/nginx name=access.log.1 base=access.log ext=1
    dir=. name=backup.tar.gz base=backup.tar ext=gz
    dir=/home/student name=.bashrc base=.bashrc ext=
    dir=. name=docs base=docs ext=
    dir=/ name=etc base=etc ext=
    ```
    No arguments: `usage:`, exit 2.
16. **`svc.sh NAME`** prints the command line for a service configured by
    **environment variables named after it**: for `web-api` the prefix is
    `WEB_API_` (upper case, `-` → `_`).
    - `${PREFIX}IMAGE` is required. Unset or empty:
      `error: WEB_API_IMAGE is not set` on stderr, exit 1.
    - `${PREFIX}PORT` defaults to `8080`, `${PREFIX}WORKERS` to `2`.
    - `${PREFIX}DEBUG` set and not empty: append ` --debug`.
    - `${PREFIX}TOKEN` set and not empty: append ` token=` plus its
      **first 4 characters** and `****` (never print the whole secret).
    ```
    $ WEB_API_IMAGE=shop:1.4 WEB_API_DEBUG=1 WEB_API_TOKEN=s3cr3tvalue ./svc.sh web-api
    run web-api image=shop:1.4 port=8080 workers=2 --debug token=s3cr****
    ```
    NAME must be lower-case letters, digits and `-`, starting with a
    letter; anything else or no argument: `usage:`, exit 2.

When you are done: `kata check e27`. Stuck? `kata hint e27`.
