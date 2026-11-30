# Learn: viewing files

Most of an admin's day is **reading text**: logs, configs, command output.
Pick the right tool for the size and the part you need.

| Need | Tool |
|------|------|
| whole small file | `cat` |
| big file, scroll and search | `less` |
| the beginning | `head` |
| the end, or watch it grow | `tail`, `tail -f` |
| count lines/words/bytes | `wc` |
| a range of lines | `sed -n 'A,Bp'` or `head \| tail` |
| hidden characters | `cat -A` |
| text inside a binary | `strings` |
| raw bytes | `xxd`, `od -c` |

---

## 1. `cat`: concatenate and print

```bash
cat file                   # print the whole file
cat a b c                  # print several, one after another
cat a b > combined         # join files into one
cat -n file                # number every line
cat -b file                # number only non-empty lines
cat -s file                # squeeze runs of blank lines into one
cat -A file                # show invisible characters (see below)
tac file                   # reverse: last line first
```

`cat -A` (same as `-vET`) makes the invisible visible:

| Shown as | Character |
|----------|-----------|
| `$` | end of line |
| `^I` | TAB |
| `^M` | carriage return (Windows line endings `\r\n` show as `^M$`) |
| `M-...` | non-ASCII bytes |

Typical bugs it reveals: trailing spaces before `$`, tabs in YAML, a script
saved on Windows that fails with `/bin/bash^M: bad interpreter`. Fix
Windows line endings with `sed -i 's/\r$//' file` or `dos2unix file`.

## 2. `less`: the pager

`less file` or `command | less`. It doesn't load the whole file, so it is fine
for multi-GB logs.

| Key | Action |
|-----|--------|
| `Space` / `b` | page down / page up |
| `j` / `k` or arrows | line down / up |
| `g` / `G` | go to the start / end |
| `50g` | go to line 50 |
| `/text` | search forward, `?text` backward |
| `n` / `N` | next / previous match |
| `&text` | show **only** lines matching text (`&` + Enter shows everything again) |
| `=` | show the current position: line numbers, bytes, percent |
| `-N` | toggle line numbers (as a key inside less) |
| `-S` | toggle wrapping of long lines (then ← → scroll sideways) |
| `F` | follow the end like `tail -f`. `Ctrl+C` stops following |
| `v` | open the file in your editor |
| `h` | help |
| `q` | quit |

```bash
less -N file         # with line numbers
less -S file         # no wrapping (good for wide logs/CSV)
less +G file         # start at the end
less +/ERROR file    # start at the first ERROR
less -R file         # show colours (raw control codes)
less +F file         # start in follow mode
```

`more` is the older, simpler pager. `view` opens vim read-only.

## 3. `head`: the beginning

```bash
head file            # first 10 lines
head -n 15 file      # first 15 lines (old form: head -15)
head -n -5 file      # everything EXCEPT the last 5 lines
head -c 100 file     # first 100 bytes
head -n 1 *.conf     # first line of each file, with ==> name <== headers
head -q -n 1 *.conf  # ... without headers
```

## 4. `tail`: the end

```bash
tail file            # last 10 lines
tail -n 5 file       # last 5
tail -n +995 file    # from line 995 to the end ("+" = starting at line N)
tail -n +2 data.csv  # skip a header line
tail -c 200 file     # last 200 bytes
tail -f app.log      # FOLLOW: print new lines as they are written (Ctrl+C to stop)
tail -F app.log      # follow by NAME: survives log rotation / file recreated
tail -f a.log b.log  # follow several files
tail -f app.log | grep --line-buffered ERROR   # follow only errors
tail -n 0 -f app.log # follow, but start with no old lines
tail --pid=1234 -f f # stop following when process 1234 exits
```

`tail -f` follows the file descriptor. If logrotate renames `app.log` and
creates a new one, `-f` keeps watching the old file. **`-F`** reopens it by
name. Use `-F` on real servers.

## 5. A range of lines

```bash
sed -n '100,110p' file            # lines 100-110
sed -n '42p' file                 # only line 42
sed -n '100,$p' file              # line 100 to the end
head -n 110 file | tail -n 11     # the same with head+tail (110-100+1 = 11)
awk 'NR>=100 && NR<=110' file     # the same with awk
```

## 6. `wc`: word count

```bash
wc file              # lines  words  bytes  name
wc -l file           # lines (= number of newline characters)
wc -w file           # words
wc -c file           # bytes
wc -m file           # characters (differs from bytes for UTF-8)
wc -L file           # length of the longest line
wc -l *.log          # one line per file + a "total" line
wc -l < file         # only the number, no file name
ls | wc -l           # count anything that prints one item per line
```

`wc -l file` prints `1000 file`. When you need **only the number** (in a
script or an answer file), redirect stdin: `wc -l < file`. Then wc doesn't
know the name and doesn't print it.

A last line without a trailing newline is not counted by `wc -l`.

## 7. Numbering: `nl`

```bash
nl file              # number non-empty lines (like cat -b)
nl -ba file          # number all lines
```

## 8. Binary files

```bash
file firmware.bin          # what is it?
strings firmware.bin       # printable text runs (4+ chars) inside a binary
strings -n 8 file          # only runs of 8+ chars
strings /usr/bin/ls | grep -i usage
xxd file | head            # hex dump with ASCII column
xxd -s 0x100 -l 64 file    # 64 bytes from offset 0x100
od -c file | head          # characters, escapes shown (\r \n \t \0)
hexdump -C file | head     # canonical hex+ASCII (if installed)
```

Never `cat` a binary: the terminal will interpret random bytes as control
codes. If it happens, type `reset`.

## 9. Comparing and checking

```bash
diff a.conf b.conf         # line differences
diff -u a.conf b.conf      # unified format (like git)
cmp a.bin b.bin            # first differing byte
md5sum file / sha256sum f  # checksum: did the file change?
```

## Cheat sheet

**Whole files**

| Command | Does |
|---|---|
| `cat -n f` | with line numbers |
| `cat -A f` | show tabs `^I`, line ends `$` |
| `cat -s f` | squeeze blank lines |
| `tac f` | reversed |
| `nl -ba f` | number all lines |

**`less`**

| Key | Does |
|---|---|
| `less -N` / `-S` | line numbers / no wrap |
| `less +G` / `+F` | start at end / follow |
| `/pat` `n` `N` | search, next, previous |
| `g` / `G` | top / bottom |
| `=` | position info |
| `F` | follow (like `tail -f`) |
| `&pat` | show only matching lines |
| `q` | quit |

**Parts of a file**

| Command | Does |
|---|---|
| `head -n N f` | first N lines |
| `head -n -N f` | all but last N |
| `tail -n N f` | last N lines |
| `tail -n +N f` | from line N on |
| `head -c N` / `tail -c N` | bytes instead of lines |
| `tail -f` / `-F` | follow (survives rotation) |
| `sed -n 'A,Bp' f` | lines A to B |

**Counting and other formats**

| Command | Does |
|---|---|
| `wc -l` / `-w` / `-c` | lines / words / bytes |
| `wc -L` | longest line |
| `wc -l < f` | count without filename |
| `file f` | type of content |
| `strings f` | text in a binary |
| `xxd f` / `od -c f` | hex / characters |
| `diff -u a b` | differences |
| `sha256sum f` | checksum |
