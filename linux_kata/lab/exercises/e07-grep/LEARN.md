# Learn: grep and regular expressions

`grep` prints the lines that match a pattern. It's the tool you'll use most
often on a server: in logs, configs, command output and source trees.

```bash
grep PATTERN file...
command | grep PATTERN
```

---

## 1. Everyday options

```bash
grep ERROR app.log            # lines containing ERROR
grep -i error app.log         # ignore case: error, Error, ERROR
grep -v DEBUG app.log         # invert: lines NOT containing DEBUG
grep -c ERROR app.log         # count matching lines
grep -n ERROR app.log         # prefix with line numbers
grep -w fail app.log          # whole word: not "failed", not "failure"
grep -x 'yes' file            # the whole line must match
grep -o 'id=[0-9]*' app.log   # print only the matching part, one per line
grep -m 5 ERROR app.log       # stop after 5 matches
grep -q ERROR app.log         # quiet: only the exit code (for if/&&)
grep -h / -H                  # hide / show file names
grep --color=auto ...         # highlight matches (usually aliased already)
```

Exit codes: **0** = match found, **1** = no match, **2** = error. Use them in
scripts: `if grep -q '^bob:' /etc/passwd; then ...`.

## 2. Context

```bash
grep -A 3 Traceback app.log   # 3 lines After each match
grep -B 2 ERROR app.log       # 2 lines Before
grep -C 2 ERROR app.log       # 2 lines of Context on both sides
```

Groups of matches are separated by `--` lines.

## 3. Several patterns

```bash
grep -e ERROR -e WARN app.log     # either pattern
grep -E 'ERROR|WARN' app.log      # same, with an extended regex
grep -vE 'INFO|DEBUG' app.log     # neither
grep -f patterns.txt app.log      # patterns from a file, one per line
grep ERROR app.log | grep -v test # AND: chain greps
```

## 4. Searching many files

```bash
grep -r TODO src/                      # recursive
grep -R TODO src/                      # recursive, following symlinks
grep -rl TODO src/                     # only the names of matching files
grep -rL TODO src/                     # names of files WITHOUT a match
grep -rn TODO src/                     # file:line:text
grep -r --include='*.py' TODO src/     # only .py files
grep -r --exclude='*.min.js' foo .     # skip some files
grep -r --exclude-dir=.git foo .       # skip directories
grep -rI foo .                         # skip binary files
grep -rl password /etc 2>/dev/null     # hide "Permission denied" errors
grep -c ERROR *.log                    # count per file
```

## 5. Regular expressions

grep has three dialects:

| Flag | Dialect | Notes |
|------|---------|-------|
| (none) | **basic** (BRE) | `? + { } \| ( )` must be escaped to be special: `\+` |
| `-E` | **extended** (ERE) | `? + { } \| ( )` are special as written. **Use this** (`egrep` is the old name) |
| `-P` | Perl (PCRE) | `\d`, `\s`, lookarounds, lazy `*?` |
| `-F` | **fixed string** | no regex at all: every character is literal (`fgrep`) |

### The building blocks (ERE)

| Pattern | Matches |
|---------|---------|
| `abc` | the text abc anywhere in the line |
| `.` | any one character |
| `^` / `$` | start / end of the line |
| `[abc]` | one of a, b, c |
| `[a-z]`, `[0-9]` | one character in the range |
| `[^0-9]` | one character that is NOT a digit |
| `*` | the previous item 0 or more times |
| `+` | 1 or more times |
| `?` | 0 or 1 time (optional) |
| `{3}` / `{2,4}` / `{2,}` | exactly 3 / 2 to 4 / 2 or more times |
| `(ab)+` | group |
| `a\|b` → `a|b` | alternative (in ERE just `|`) |
| `\b` / `\<` `\>` | word boundary / start / end of a word |
| `\.` | a literal dot (escape special characters) |

POSIX classes (inside brackets): `[[:digit:]]`, `[[:alpha:]]`,
`[[:alnum:]]`, `[[:space:]]`, `[[:upper:]]`, `[[:lower:]]`, `[[:punct:]]`.

### Examples

```bash
grep '^root' /etc/passwd                 # lines starting with root
grep 'bash$' /etc/passwd                 # lines ending with bash
grep -E '^[^#]' nginx.conf               # lines whose first character is not #
grep -vE '^\s*(#|$)' nginx.conf          # drop comments (even indented) and empty lines
grep -E '[0-9]{3}-[0-9]{4}' file         # 555-1234
grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' log    # IPv4 addresses
grep -oE '[[:alnum:]._%+-]+@[[:alnum:].-]+\.[a-z]{2,}' file   # e-mail addresses
grep -E '" 5[0-9]{2} ' access.log        # HTTP 5xx in a combined-format log
grep -E 'error|fail(ed|ure)?' app.log    # error, fail, failed, failure
grep -P '\d+ms' app.log                  # Perl: \d = digit
grep -oP '(?<=user=)\w+' app.log         # Perl lookbehind: the word after "user="
```

`\s` (whitespace) and `\w` (word character) work in GNU grep's `-E` too.
`\d` needs `-P`.

### Quote your patterns

Always put the pattern in **single quotes**. Otherwise the shell expands
`*`, `$`, `?`, `[ ]` and `|` before grep sees them. `grep error|warn file`
pipes into a command called `warn`.

### Literal special characters: `-F`

```bash
grep '[cache.*]' log    # a bracket expression: matches ANY line with c, a, h, e, . or *
grep -F '[cache.*]' log # the literal text [cache.*]
grep -F '$HOME' file    # literal $HOME (single quotes stop the shell, -F stops grep)
grep -- '-v' file       # a pattern that starts with "-"
```

### IP addresses

Admins often must find IP addresses in logs: the attackers in a firewall
log, the clients in an access log, the address of a host.

```bash
IP='([0-9]{1,3}\.){3}[0-9]{1,3}'                   # simple IPv4 pattern (keep it in a variable)
grep -oE "$IP" fw.log                              # every IPv4 address, one on each line
grep -oE "\b$IP\b" fw.log                          # not part of a longer string of digits
grep -oE "$IP" fw.log | sort -u                    # each address one time
grep -oE "$IP" fw.log | sort | uniq -c | sort -rn | head -n 5   # the most frequent addresses
grep -oE 'SRC=[0-9.]+' fw.log | cut -d= -f2        # only the address after a key (SRC=)
grep -oP '(?<=SRC=)[0-9.]+' fw.log                 # the same with a Perl lookbehind
grep -wF 10.0.0.4 fw.log                           # exactly 10.0.0.4, not 10.0.0.40
grep -cwF 10.0.0.4 fw.log                          # the number of lines with exactly 10.0.0.4
grep -E '^(10\.|192\.168\.)' ips.txt               # private ranges 10.x.x.x and 192.168.x.x
grep -E '^172\.(1[6-9]|2[0-9]|3[01])\.' ips.txt    # private range 172.16.x.x to 172.31.x.x
sort -V ips.txt                                    # sort addresses in numerical order
sort -t. -k1,1n -k2,2n -k3,3n -k4,4n ips.txt       # the same with sort keys
ip -br addr | grep -oE "$IP/[0-9]+"                # the addresses of this machine, with prefix
grep -oE '([0-9a-fA-F]{0,4}:){2,7}[0-9a-fA-F]{0,4}' log   # IPv6 (rough pattern)
```

Know these problems:

- In a regex, `.` matches **any** character. `grep 10.0.0.4` also finds
  `10a0b0c4` and `10.0.0.40`. Use `\.` in a regex, or `-F` for fixed text.
  Add `-w` to stop at the end of the address. `.` is not a word
  character, thus `-w 10.0.0.4` does not find `10.0.0.40`.
- The simple pattern also finds text that is not an address:
  `999.1.1.1`, or the first 4 parts of the version `2.4.1.7.3`. If this
  is a problem, use a strict pattern for each part (0 to 255):

  ```bash
  O='(25[0-5]|2[0-4][0-9]|1[0-9]{2}|[1-9]?[0-9])'
  grep -oE "\b$O\.$O\.$O\.$O\b" fw.log
  ```

- Plain `sort` puts `10.0.0.100` before `10.0.0.20`. This order is
  correct for `uniq` and `comm`. For a list that people read, use
  `sort -V`.

## 6. grep in pipelines

```bash
ps aux | grep '[n]ginx'          # the [n] trick: grep doesn't match itself
ss -tlnp | grep ':22 '
history | grep -i docker
dmesg | grep -iE 'error|fail|oom'
journalctl -u ssh | grep 'Failed password' | grep -oE 'from [0-9.]+' | sort | uniq -c
tail -f app.log | grep --line-buffered ERROR
zgrep ERROR app.log.2.gz         # grep inside gzip-compressed files
```

`pgrep nginx` replaces `ps | grep nginx` when you only need PIDs.

## Cheat sheet

**Options**

| Option | Does |
|---|---|
| `-i` | ignore case |
| `-v` | lines that do NOT match |
| `-c` | count matching lines |
| `-n` | line numbers |
| `-w` / `-x` | whole word / whole line |
| `-o` | only the match |
| `-l` / `-L` | files that match / don't |
| `-h` / `-H` | hide / show filename |
| `-r` | recursive |
| `--include='*.py'` / `--exclude-dir=.git` | limit recursion |
| `-A N` / `-B N` / `-C N` | N lines after / before / around |
| `-m N` | stop after N matches |
| `-q` | quiet, exit code only |
| `-e P -e Q` | several patterns |
| `-f file` | patterns from file |

**Pattern types**

| Option | Does |
|---|---|
| `-E` | extended: `+ ? \| ()` without backslash |
| `-F` | fixed string, no regex |
| `-P` | Perl regex (`\d`, lookahead) |

**Regex**

| Pattern | Matches |
|---|---|
| `^` / `$` | start / end of line |
| `.` | any character |
| `[abc]` / `[^abc]` | one of / none of |
| `*` `+` `?` | 0+ / 1+ / 0 or 1 |
| `{n,m}` | n to m times |
| `(a\|b)` | a or b |
| `\b` | word boundary |
