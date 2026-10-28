# Bash Kata: grep

**Topics:** grep options, BRE/ERE/PCRE, anchors, classes, quantifiers, backreferences, recursive search, context, exit codes, pipelines

**Reference:** [reference/11_grep.md](reference/11_grep.md)

---

## Setup

Run this once (and again whenever you want a clean sandbox). It builds `~/kata_lab/grep` with logs, source code, config and data files.

```bash
LAB=~/kata_lab/grep
rm -rf "$LAB" && mkdir -p "$LAB"/{logs,src,config,data,vendor} && cd "$LAB" || exit 1

cat > logs/app.log <<'LOG'
2024-03-01 08:00:01 INFO  [auth] User alice logged in from 192.168.1.10
2024-03-01 08:00:05 DEBUG [db] Query took 12ms
2024-03-01 08:01:17 WARN  [auth] Failed login for bob from 10.0.0.5
2024-03-01 08:01:18 WARN  [auth] Failed login for bob from 10.0.0.5
2024-03-01 08:01:19 ERROR [auth] Account bob locked after 3 failures
2024-03-01 08:02:00 INFO  [api] GET /users 200 34ms
2024-03-01 08:02:03 ERROR [db] Connection refused: host=db01 port=5432
2024-03-01 08:02:04 INFO  [db] Retrying connection (attempt 2)
2024-03-01 08:02:09 ERROR [db] Connection refused: host=db01 port=5432
2024-03-01 08:02:15 INFO  [db] Connected to db02
2024-03-01 08:03:00 INFO  [api] POST /orders 201 120ms
2024-03-01 08:03:30 WARN  [api] Slow request: GET /reports 2500ms
2024-03-01 08:04:00 INFO  [auth] User carol logged in from 172.16.0.3
2024-03-01 08:04:10 error [worker] lowercase error from legacy job
2024-03-01 08:05:00 INFO  [worker] Processed 1500 jobs, 0 errors
2024-03-01 08:06:00 INFO  [auth] User alice logged out
LOG

cat > logs/access.log <<'LOG'
192.168.1.10 - - [01/Mar/2024:08:00:01] "GET /index.html HTTP/1.1" 200 5120
10.0.0.5 - - [01/Mar/2024:08:01:17] "POST /login HTTP/1.1" 401 128
10.0.0.5 - - [01/Mar/2024:08:01:18] "POST /login HTTP/1.1" 401 128
10.0.0.5 - - [01/Mar/2024:08:01:19] "POST /login HTTP/1.1" 403 64
192.168.1.10 - - [01/Mar/2024:08:02:00] "GET /users HTTP/1.1" 200 2048
172.16.0.3 - - [01/Mar/2024:08:04:00] "GET /admin HTTP/1.1" 302 0
203.0.113.7 - - [01/Mar/2024:08:04:30] "GET /wp-login.php HTTP/1.1" 404 312
203.0.113.7 - - [01/Mar/2024:08:04:31] "GET /.env HTTP/1.1" 404 312
192.168.1.10 - - [01/Mar/2024:08:05:00] "GET /reports HTTP/1.1" 500 87
172.16.0.3 - - [01/Mar/2024:08:06:00] "GET /index.html HTTP/1.1" 200 5120
LOG

cat > src/app.py <<'PY'
import os
import sys

# TODO: read config from env
DEBUG = True

def connect(host, port):
    """Connect to the database."""
    return None  # FIXME: implement

def parse_args(argv):
    return argv[1:]

class UserService:
    def get_user(self, user_id):
        return {"id": user_id}

def main():
    print("version 1.2.3")
    print("errors: none")
PY

cat > src/utils.js <<'JS'
// TODO: add tests
function formatDate(d) {
  return d.toISOString();
}

const add = (a, b) => a + b;

function parseArgs(argv) {
  return argv.slice(2); // FIXME: validate
}

module.exports = { formatDate, add, parseArgs };
JS

cat > src/README.md <<'MD'
# Source

This is is a small demo project.
Run `app.py` to start. The the config lives in config/.
Version: 1.2.3
Build id: 1x2y3
MD

cat > config/server.conf <<'CONF'
# Server configuration
# --------------------

host = 0.0.0.0
port = 8080

  # indented comment
log_level = info
max_connections = 100

; ini-style comment
timeout = 30
CONF

cat > data/contacts.txt <<'TXT'
Alice Smith <alice@example.com> 555-123-4567
Bob Jones <bob.jones@mail.example.org> (555) 987-6543
Carol White <carol@invalid> 5551234567
Dave Brown <dave_b@example.co.uk> 555.222.3333
Eve <not-an-email@> 123-45-678
TXT

printf 'alice,admin,active\nbob,user,locked\ncarol,user,active\ndave,admin,inactive\n' > data/users.csv
printf 'ERROR\nWARN\n' > data/patterns.txt
printf 'vendor TODO: not ours\n' > vendor/lib.js
printf 'binary\0data with ERROR inside\n' > data/blob.bin

echo "Lab ready in $LAB"
```

Run all exercises from `~/kata_lab/grep`. Open the files with `cat` first so you know what you are searching.

```text
logs/app.log        application log: timestamp, LEVEL, [component], message
logs/access.log     web server access log: ip, time, "request", status, bytes
src/app.py          Python with TODO/FIXME, functions, a class
src/utils.js        JavaScript with TODO/FIXME
src/README.md       contains doubled words and version strings
config/server.conf  key = value with #, ; and blank lines
data/contacts.txt   names, emails (some invalid), phone numbers in mixed formats
data/users.csv      name,role,status
data/patterns.txt   one pattern per line
data/blob.bin       contains a NUL byte (grep treats it as binary)
vendor/lib.js       third-party code you usually want to skip
```

---

## Part 1: Core options

### Exercise 1: Basic match

**Problem:** Print the lines in `logs/app.log` that contain `ERROR`. Expect 3.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 2: Ignore case

**Problem:** Now match `error` in any case. How many lines, and why is the number larger than 3?

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 3: Invert

**Problem:** Print every line of `logs/app.log` that is **not** `INFO`.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 4: Count

**Problem:** Count the `WARN` lines without using `wc`.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 5: Line numbers

**Problem:** Show the line numbers of every line that mentions `Connection`.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 6: Whole words

**Problem:** `grep -i error` also matches `0 errors`. Match only the whole word `error` in any case. Which line is dropped?

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 7: Whole line

**Problem:** In `config/server.conf`, print the line only if the entire line is exactly `host = 0.0.0.0`.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 8: Only the match

**Problem:** Extract every duration (`12ms`, `34ms`, ...) from `logs/app.log`, one per line, and nothing else.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 9: Prefix control

**Problem:**
1. Search `src/*` for `TODO` without the file name prefix.
2. Search the single file `src/app.py` but **force** the file name prefix to appear.

**Your solution:**

```bash
# Write your solution here
```

---

## Part 2: Many files

### Exercise 10: Which files?

**Problem:**
1. Recursively list the files under `.` that contain `TODO`. Print file names only.
2. List the files in `src` that do **not** contain `TODO`.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 11: Include and exclude

**Problem:**
1. Recursively find `TODO`, but only in `*.py` and `*.js` files, with line numbers.
2. Recursively find `TODO` everywhere except the `vendor` directory.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 12: Binary files

**Problem:** `grep ERROR data/blob.bin` prints `binary file matches` instead of the line.
1. Force grep to print the line.
2. Recursively list the files containing `ERROR` while **skipping** binary files.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 13: NUL-safe pipeline

**Problem:** Pass the files under `src` that contain `TODO` to `wc -l`. Make it safe for file names with spaces and newlines.

**Your solution:**

```bash
# Write your solution here
```

---

## Part 3: Context

### Exercise 14: Before and after

**Problem:** Show the line containing `locked` together with one line before and one line after it. Then show 1 line of context around `Connected to` using a single option.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 15: Stop early

**Problem:** Print only the first 2 `ERROR` lines. Why is this better than `grep ERROR | head -2` on a 10 GB file?

**Your solution:**

```bash
# Write your solution here
```

---

## Part 4: Regular expressions

### Exercise 16: Alternation

**Problem:** Match `ERROR` or `WARN` lines in three ways:
1. with `-E`
2. with basic regex (no `-E`)
3. with two `-e` options

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 17: Patterns from a file

**Problem:** `data/patterns.txt` contains one pattern per line. Use it to search `logs/app.log`.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 18: Anchors

**Problem:** In `config/server.conf`:
1. print the lines that **start** with `#`
2. count the empty lines

In `logs/app.log`:

3. count the lines that **end** with `ms`

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 19: The dot is not a dot

**Problem:** `grep "1.2.3" src/*` matches `Build id: 1x2y3`. Explain why, and fix it in two different ways.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 20: Literal brackets

**Problem:** Count the lines of `logs/app.log` that contain the literal text `[db]`. Try `grep "[db]"` first and explain what it matches.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 21: Strip comments and blanks

**Problem:** Show only the effective settings in `config/server.conf`. Drop the empty lines, whitespace-only lines, and comments starting with `#` or `;`, including indented ones. Expect 5 lines.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 22: IP addresses

**Problem:** Extract the unique IPv4 addresses from `logs/app.log`, sorted.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 23: Emails

**Problem:** Extract the valid-looking emails from `data/contacts.txt`. The `carol@invalid` and `not-an-email@` entries must **not** match.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 24: Phone numbers

**Problem:** Extract the phone numbers in all these formats: `555-123-4567`, `(555) 987-6543`, `5551234567`, `555.222.3333`. Eve's `123-45-678` must not match.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 25: Doubled words (backreferences)

**Problem:** Find the lines in `src/README.md` that contain a doubled word such as `is is`. Then make it case-insensitive so that `The the` is caught too.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 26: Perl regex: \K and lookahead

**Problem:** Using `grep -P`:
1. print only the host **names** after `host=` (`db01`), without the `host=` part
2. print the largest number that is immediately followed by `ms`

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 27: Function definitions

**Problem:** List every `def`, `class` and `function` definition in `src/*` with line numbers. Indented methods count too.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 28: Just the function names

**Problem:** Print only the names of the Python functions in `src/app.py` (`connect`, `parse_args`, ...), one per line.

**Your solution:**

```bash
# Write your solution here
```

---

## Part 5: Scripting and pipelines

### Exercise 29: Exit codes

**Problem:** Write an `if` statement that prints `ALERT` when `logs/app.log` contains `locked`, and produces no grep output. Then find out the exit codes for: a match, no match, and a missing file.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 30: AND

**Problem:** grep has no AND operator. Print the lines that contain both `auth` **and** `bob`:
1. with a pipe
2. with a single `grep -P` using lookaheads

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 31: HTTP status histogram

**Problem:** From `logs/access.log`, count how often each HTTP status code appears, most frequent first.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 32: Failing requests

**Problem:** Count the requests in `logs/access.log` with a 4xx or 5xx status. Don't let the byte count column cause false matches.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 33: Top talker

**Problem:** Which IP address made the most requests in `logs/access.log`?

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 34: Errors by component

**Problem:** For the `ERROR` lines only (uppercase), count how many came from each component (`[auth]`, `[db]`, ...).

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 35: CSV filter

**Problem:** From `data/users.csv`, print the admins whose status is **not** `active`.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 36: Security sweep

**Problem:** In `logs/access.log`, find the IPs that requested suspicious paths (`wp-login`, `.env`, `/admin`). Print each IP once.

**Your solution:**

```bash
# Write your solution here
```

---

<details>
<summary>Click to reveal solutions</summary>

### Solution 1
```bash
grep ERROR logs/app.log
```

### Solution 2
```bash
grep -i error logs/app.log      # 5: adds "error [worker] lowercase..." and "0 errors"
```

### Solution 3
```bash
grep -v INFO logs/app.log
```

### Solution 4
```bash
grep -c WARN logs/app.log       # counts LINES, not occurrences
```

### Solution 5
```bash
grep -n Connection logs/app.log
```

### Solution 6
```bash
grep -iw error logs/app.log     # drops "Processed 1500 jobs, 0 errors"
```

### Solution 7
```bash
grep -x "host = 0.0.0.0" config/server.conf
# (Strictly the dots should be escaped or use -F, see Exercise 19.)
grep -Fx "host = 0.0.0.0" config/server.conf
```

### Solution 8
```bash
grep -o '[0-9]*ms' logs/app.log
grep -oE '[0-9]+ms' logs/app.log     # + avoids matching a bare "ms"
```

### Solution 9
```bash
grep -h TODO src/*
grep -H TODO src/app.py
```

### Solution 10
```bash
grep -rl TODO .
grep -rL TODO src
```

### Solution 11
```bash
grep -rn --include='*.py' --include='*.js' TODO .
grep -rn --exclude-dir=vendor TODO .
```

### Solution 12
```bash
grep -a ERROR data/blob.bin           # treat binary as text
grep -rIl ERROR .                     # -I = skip binary files
```

### Solution 13
```bash
grep -rlZ TODO src | xargs -0 wc -l   # -Z ends each file name with NUL instead of newline
```

### Solution 14
```bash
grep -B1 -A1 locked logs/app.log
grep -C1 "Connected to" logs/app.log
```

### Solution 15
```bash
grep -m2 ERROR logs/app.log
# -m stops reading the file after N matches. With "| head", grep keeps working
# until head exits and the next write gets SIGPIPE, and in some setups
# (e.g. grep -c, or output buffered elsewhere) it reads the whole file.
```

### Solution 16
```bash
grep -E 'ERROR|WARN' logs/app.log
grep 'ERROR\|WARN' logs/app.log       # GNU BRE: \| is alternation
grep -e ERROR -e WARN logs/app.log
```

### Solution 17
```bash
grep -f data/patterns.txt logs/app.log
```

### Solution 18
```bash
grep '^#' config/server.conf
grep -c '^$' config/server.conf       # 3
grep -c 'ms$' logs/app.log            # 4
```

### Solution 19
```bash
# "." means "any single character", so 1.2.3 also matches 1x2y3.
grep '1\.2\.3' src/*
grep -F '1.2.3' src/*                 # -F = fixed string, no regex at all
```

### Solution 20
```bash
# "[db]" is a bracket expression: ONE character, either d or b. It matches almost every line.
grep -cF '[db]' logs/app.log          # 5
grep -c '\[db\]' logs/app.log
```

### Solution 21
```bash
grep -Ev '^[[:space:]]*([#;]|$)' config/server.conf
```

### Solution 22
```bash
grep -oE '\b([0-9]{1,3}\.){3}[0-9]{1,3}\b' logs/app.log | sort -u
```

### Solution 23
```bash
grep -oE '[[:alnum:]._%+-]+@[[:alnum:].-]+\.[[:alpha:]]{2,}' data/contacts.txt
```

### Solution 24
```bash
grep -oE '\(?[0-9]{3}\)?[ .-]?[0-9]{3}[ .-]?[0-9]{4}' data/contacts.txt
```

### Solution 25
```bash
grep -E '\b(\w+) \1\b' src/README.md
grep -iE '\b(\w+) \1\b' src/README.md
```

### Solution 26
```bash
grep -oP 'host=\K\w+' logs/app.log | sort -u        # \K = "forget what matched so far"
grep -oP '\d+(?=ms)' logs/app.log | sort -n | tail -1   # (?=...) = lookahead, not part of match
```

### Solution 27
```bash
grep -nE '^\s*(def|class|function) \w+' src/*
```

### Solution 28
```bash
grep -oP '^\s*def \K\w+' src/app.py
# Without PCRE:
grep -oE '^\s*def \w+' src/app.py | awk '{print $2}'
```

### Solution 29
```bash
if grep -q locked logs/app.log; then echo ALERT; fi

grep -q locked  logs/app.log; echo $?   # 0 = match
grep -q nope    logs/app.log; echo $?   # 1 = no match
grep -q x  missing.txt;       echo $?   # 2 = error
# Careful: with "set -e", a grep that finds nothing (exit 1) kills the script.
#   count=$(grep -c foo file || true)
```

### Solution 30
```bash
grep auth logs/app.log | grep bob
grep -P '^(?=.*auth)(?=.*bob)' logs/app.log
```

### Solution 31
```bash
grep -oE '" [0-9]{3} ' logs/access.log | tr -d '" ' | sort | uniq -c | sort -rn
# or with awk (status is field 8 here):
# awk '{print $8}' logs/access.log | sort | uniq -c | sort -rn
```

### Solution 32
```bash
grep -cE '" [45][0-9]{2} ' logs/access.log   # 6; the '" ' anchor stops matches in the byte column
```

### Solution 33
```bash
grep -oE '^[0-9.]+' logs/access.log | sort | uniq -c | sort -rn | head -1
```

### Solution 34
```bash
grep -w ERROR logs/app.log | grep -oE '\[[a-z]+\]' | sort | uniq -c | sort -rn
```

### Solution 35
```bash
grep ',admin,' data/users.csv | grep -v ',active$'
```

### Solution 36
```bash
grep -E '"[A-Z]+ /(wp-login|\.env|admin)' logs/access.log | grep -oE '^[0-9.]+' | sort -u
```

</details>
