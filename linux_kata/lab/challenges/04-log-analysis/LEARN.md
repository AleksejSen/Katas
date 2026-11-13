# Learn: log analysis with pipes

On a server you rarely have Excel or a dashboard. You have text files and
small tools that each do one thing well. The **pipe** `|` sends one command's
output into the next command's input. Chaining 4–6 small tools answers almost
any question about a log file.

---

## 1. Pipes and redirection basics

```bash
cmd1 | cmd2            # stdout of cmd1 → stdin of cmd2
cmd > file             # write stdout to file (overwrite)
cmd >> file            # append
cmd 2> errors.txt      # stderr to a file
cmd > out.txt 2>&1     # stdout and stderr to the same file
cmd 2>/dev/null        # throw errors away
cmd | tee file         # show on screen AND write to file
```

**Work iteratively.** Run the first stage, look at the output, add the next
stage. Put `| head` on the end while you experiment so big files don't flood
your terminal.

---

## 2. Know your log format first

```bash
head -3 /var/log/nginx/access.log
tail -f /var/log/nginx/access.log      # follow new lines live (Ctrl+C to stop)
less /var/log/nginx/access.log         # page through; / to search, q to quit
wc -l /var/log/nginx/access.log        # how many lines
```

nginx/Apache "combined" format, split on spaces:

```
203.0.113.45 - - [14/Mar/2024:10:23:45 +0000] "GET /api/v1/items?page=2 HTTP/1.1" 200 36533 "-" "curl/8.4.0"
$1           $2 $3 $4                  $5     $6   $7                  $8        $9  $10
```

| Field | Content |
|-------|---------|
| `$1` | client IP |
| `$4` | `[date:time` |
| `$6` | `"METHOD` (with the quote) |
| `$7` | URL path + query string |
| `$9` | HTTP status code |
| `$10` | response size in bytes |

The user agent contains spaces, so its field numbers vary. Count from the end
with `$NF` (last field) and `$(NF-1)` in awk.

---

## 3. The tools

### `grep`: keep matching lines

```bash
grep 'Failed password' auth.log         # lines containing the text
grep -v 'bot' access.log                # lines NOT matching (-v = invert)
grep -c ' 404 ' access.log              # count matching lines
grep -i 'error' app.log                 # case-insensitive
grep -E '(404|500) [0-9]+ ' access.log  # extended regex (| + ? {} without backslashes)
grep -oE '[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+' auth.log   # -o: print only the match
grep -A2 -B1 'panic' app.log            # 2 lines After, 1 Before each match
grep -r 'timeout' /etc/nginx/           # recursive through a directory
zgrep 'error' app.log.2.gz              # grep inside gzip files
```

### `cut`: pick columns by delimiter

```bash
cut -d' ' -f1 access.log          # field 1, split on a single space
cut -d: -f1,7 /etc/passwd         # fields 1 and 7
cut -d'?' -f1                     # everything before the first ?
cut -c1-10                        # characters 1 to 10
```

`cut` treats **every** delimiter as a separator, so two spaces in a row make
an empty field. For whitespace-separated logs, `awk` is safer.

### `awk`: columns, filters, math

awk splits each line into fields `$1 $2 ...` (by whitespace by default).
`$0` is the whole line, `NF` is the number of fields, `NR` is the line number.

```bash
awk '{print $1}' access.log                    # print column 1
awk '{print $1, $9}' access.log                # columns 1 and 9
awk '$9 == 404' access.log                     # filter: only lines where status is 404
awk '$9 == 404 {print $1}' access.log          # filter + print
awk '$9 >= 500 && $9 < 600' access.log         # numeric comparisons
awk '$7 ~ /^\/api/' access.log                 # regex match on one field
awk '{print $NF}' file                         # last field
awk -F: '{print $1}' /etc/passwd               # custom separator
awk '{sum += $10} END {print sum}' access.log  # total bytes sent
awk '{sum += $10} END {print sum/NR}' access.log   # average
awk '{c[$1]++} END {for (k in c) print c[k], k}' access.log   # count per IP
awk '$1 >= 10 {print $2}'                      # filter `uniq -c` output
```

### `sort`

```bash
sort                 # alphabetical
sort -n              # numeric (10 after 9, not after 1)
sort -rn             # numeric, biggest first
sort -u              # sort and remove duplicates
sort -k2             # sort by field 2
sort -t: -k3 -n /etc/passwd   # field 3, ":" separator, numeric
sort -h              # human sizes: 1K 5M 2G
```

### `uniq`

`uniq` only merges **adjacent** identical lines, so always `sort` first.

```bash
sort | uniq          # remove duplicates (= sort -u)
sort | uniq -c       # count each value: "    900 203.0.113.45"
sort | uniq -d       # only values that appear more than once
```

### `head`, `tail`, `wc`

```bash
head -5   tail -5   tail -n +2 (skip the first line)
wc -l (lines)   wc -w (words)   wc -c (bytes)
```

### `sed`: edit the stream

```bash
sed 's/?.*//'                 # delete from ? to the end of the line
sed 's/old/new/g'             # replace all occurrences
sed -n '100,120p' file        # print only lines 100-120
sed '/^#/d'                   # delete comment lines
```

### `tr`

```bash
tr ' ' '\n'     # spaces → newlines (one word per line)
tr -d '"'       # delete quotes
tr 'a-z' 'A-Z'  # uppercase
tr -s ' '       # squeeze repeated spaces into one (then cut works)
```

---

## 4. The famous "top N" pipeline

**Count occurrences of something and show the most frequent:**

```bash
awk '{print $1}' access.log | sort | uniq -c | sort -rn | head -5
```

| Stage | Output |
|-------|--------|
| `awk '{print $1}'` | one IP per line, in log order |
| `sort` | identical IPs next to each other |
| `uniq -c` | `    900 203.0.113.45` (count + value) |
| `sort -rn` | highest count first |
| `head -5` | top 5 |

Then `awk '{print $2}'` keeps only the value.

Change **what** you extract to answer a different question:

```bash
# top URLs
awk '{print $7}' access.log | sort | uniq -c | sort -rn | head
# top URLs without query strings
awk '{print $7}' access.log | cut -d'?' -f1 | sort | uniq -c | sort -rn | head
# status code distribution
awk '{print $9}' access.log | sort | uniq -c | sort -rn
# top IPs that got 404
awk '$9 == 404 {print $1}' access.log | sort | uniq -c | sort -rn | head
# requests per hour
awk '{print substr($4, 14, 2)}' access.log | sort | uniq -c
# top user agents (they contain spaces: split on the quote instead)
awk -F'"' '{print $6}' access.log | sort | uniq -c | sort -rn | head
# biggest responses
sort -k10 -rn access.log | head -3
```

---

## 5. Working with time ranges

```bash
grep '14/Mar/2024:10:' access.log | wc -l          # everything in hour 10
grep -c ':10:[0-9][0-9]:[0-9][0-9] ' access.log    # same, stricter
grep -E '14/Mar/2024:1[0-2]:' access.log           # 10:00 - 12:59
awk '$4 >= "[14/Mar/2024:10:30" && $4 < "[14/Mar/2024:11:00"' access.log   # string compare
```

In auth/syslog format (`Mar 14 10:23:45 host proc[pid]: msg`):

```bash
grep '^Mar 14 10:' /var/log/auth.log
```

---

## 6. Extracting values that move around: `grep -o`

In `auth.log` the IP's field number changes between messages:

```
... Failed password for root from 45.155.205.233 port 41234 ssh2
... Failed password for invalid user test from 45.155.205.233 port 50122 ssh2
```

Ways to get the IP anyway:

```bash
grep 'Failed password' auth.log | grep -oE 'from [0-9.]+' | awk '{print $2}'
grep 'Failed password' auth.log | awk '{print $(NF-3)}'        # count from the end
grep 'Failed password' auth.log | sed -E 's/.*from ([0-9.]+).*/\1/'   # capture group
```

Full brute-force report:

```bash
grep 'Failed password' /var/log/auth.log \
  | grep -oE 'from [0-9.]+' | awk '{print $2}' \
  | sort | uniq -c | sort -rn \
  | awk '$1 >= 10'
```

Real-world equivalents: `journalctl -u ssh --since "1 hour ago"` on systemd
machines, and `lastb` (failed logins from `/var/log/btmp`).

---

## 7. Useful regexes

| Pattern | Matches |
|---------|---------|
| `^text` | line starts with text |
| `text$` | line ends with text |
| `.` | any character |
| `.*` | anything (including nothing) |
| `[0-9]+` | one or more digits (`-E`) |
| `[0-9]{1,3}` | 1 to 3 digits (`-E`) |
| `(a\|b)` | a or b (`-E`) |
| `\.` | a literal dot |
| `\b` | word boundary |

IPv4 address: `grep -oE '\b([0-9]{1,3}\.){3}[0-9]{1,3}\b'`

---

## 8. Performance tips for big logs

- `grep` first, then `awk`/`sort`: filtering early makes later stages faster.
- `LC_ALL=C sort` is much faster when you don't care about locale order.
- `awk '{c[$1]++} END {...}'` counts without sorting the whole file.
- For compressed rotated logs use `zcat access.log.*.gz | ...` or `zgrep`.
- Combine old and new logs: `cat access.log.1 access.log | ...` or `zcat -f access.log*`.

---

## 9. Cheat sheet

| Question | Pipeline |
|----------|----------|
| top IPs | `awk '{print $1}' LOG \| sort \| uniq -c \| sort -rn \| head` |
| unique IPs | `awk '{print $1}' LOG \| sort -u \| wc -l` |
| status codes | `awk '{print $9}' LOG \| sort \| uniq -c \| sort -rn` |
| 404s by IP | `awk '$9==404 {print $1}' LOG \| sort \| uniq -c \| sort -rn` |
| 5xx count | `awk '$9 ~ /^5/' LOG \| wc -l` |
| requests in hour 10 | `grep -c ':10:[0-9][0-9]:[0-9][0-9] ' LOG` |
| failed SSH IPs | `grep 'Failed password' auth.log \| grep -oE 'from [0-9.]+' \| ...` |
| follow live | `tail -f LOG \| grep --line-buffered ' 500 '` |
