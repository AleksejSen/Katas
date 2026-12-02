# Learn: text processing in scripts

Bash itself is bad at crunching text, but it is great at gluing small text
tools together. Each tool reads lines on stdin (or from files) and writes
lines to stdout, so they chain with `|`.

---

## 1. grep: pick lines

```bash
grep error app.log          # lines containing "error"
grep -i error app.log       # any case
grep -w ERROR app.log       # as a whole word (not ERRORS)
grep -v '^#' app.conf       # lines NOT matching (drop comments)
grep -c ERROR app.log       # count matching lines
grep -n ERROR app.log       # with line numbers
grep -E 'WARN|ERROR' f      # extended regex: | + ? () {} without backslashes
grep -o '[0-9]\+ ms' f      # print only the matching part
grep -q ERROR f && echo y   # quiet: only the exit status (for if)
grep -r TODO src/           # recursive
```

## 2. cut, tr, sort, uniq, head, tail

```bash
cut -d, -f1 people.csv              # field 1, comma-separated
cut -d: -f1,7 /etc/passwd           # fields 1 and 7
cut -c1-10 file                     # characters 1-10

tr a-z A-Z                          # upper case
tr -d '\r'                          # delete characters (Windows line ends)
tr -s ' '                           # squeeze runs of spaces into one
tr -s ' .,;' '\n'                   # every run of separators -> one newline

sort                                # text order
sort -n / -r / -u                   # numeric / reverse / unique
sort -t, -k2,2n                     # by field 2 of a CSV, numeric
sort -k2,2nr -k1,1                  # field 2 numeric desc, then field 1
uniq                                # merge ADJACENT duplicate lines
uniq -c                             # with counts ("      3 foo")
head -n 3 / tail -n 3               # first / last lines
tail -n +2                          # from line 2 on (skip a header)
```

The classic "top N" pipeline:

```bash
cut -d' ' -f1 access.log | sort | uniq -c | sort -rn | head -n 10
```

`uniq` needs sorted input. `-k2` means "from field 2 to the end of the
line"; write `-k2,2` for field 2 only.

## 3. sed: edit lines as they stream by

```bash
sed 's/old/new/' f          # replace the first match on each line
sed 's/old/new/g' f         # every match
sed 's/old/new/2' f         # only the 2nd match
sed -E 's/([0-9]+) ms/\1ms/' f    # groups with -E, \1 in the replacement
sed 's|/usr/local|/opt|g' f       # other delimiter when the text has /
sed '/^#/d' f               # delete comment lines
sed '/^$/d' f               # delete blank lines
sed 3d f                    # delete line 3
sed -n '5,10p' f            # print only lines 5-10
sed -n '/start/,/end/p' f   # from a line matching start to one matching end
sed -e 's/a/b/' -e '/x/d' f # several commands, applied in order
sed -i 's/a/b/' f           # edit the file IN PLACE (careful)
sed -i.bak 's/a/b/' f       # in place, keep f.bak
```

## 4. awk: fields, conditions, sums

awk splits each line into fields `$1`, `$2`, ... (`$0` is the whole line,
`NF` the number of fields, `NR` the line number). A program is
`condition { action }`:

```bash
awk '{print $1}' f                          # first field (split on spaces)
awk -F, '{print $1, $3}' people.csv         # CSV; the comma in print = space
awk -F, 'NR > 1' people.csv                 # skip the header (no action = print)
awk '$3 == "ERROR"' app.log                 # exact field match
awk -F, '$2 > 30 {print $1}' people.csv     # numeric condition
awk '/timeout/ {n++} END {print n+0}' f     # count lines matching
awk -F, 'NR > 1 {s += $4} END {print s}'    # sum a column
awk -F, 'NR > 1 {s += $4; n++} END {printf "%.2f\n", s/n}'   # average
awk '{print $NF}' f                         # last field
awk -v min=30 -F, '$2 > min' people.csv     # pass a shell value in
```

### Counting by key (associative arrays)

```bash
awk '{c[$9]++} END {for (k in c) print k, c[k]}' access.log | sort
awk -F, 'NR > 1 {sum[$3] += $4} END {for (c in sum) print c, sum[c]}' people.csv
```

`for (k in c)` has no fixed order: pipe into `sort`.

## 5. Putting it into a script

```bash
#!/usr/bin/env bash
# errors-report.sh LOGFILE - error count per component
log=${1:?usage: errors-report.sh LOGFILE}

total=$(awk '$3 == "ERROR"' "$log" | wc -l)
echo "errors: $total"
awk '$3 == "ERROR" {sub(":", "", $4); c[$4]++}
     END {for (k in c) print c[k], k}' "$log" | sort -rn
```

Tips:

- Put awk programs in **single quotes**, so bash leaves `$1` alone. Pass
  shell variables with `-v name="$var"`.
- One `awk` can often replace `grep | cut | sort | uniq`. Use whatever you
  can read back next month.
- `LC_ALL=C sort` is faster and sorts by bytes; the default locale order
  may surprise you (case-insensitive, punctuation ignored).
- Test each stage of a pipeline on its own, then add the next `|`.

## Cheat sheet

| Want | Tool |
|------|------|
| lines matching / not matching | `grep PAT` / `grep -v PAT` |
| count matches | `grep -c PAT` |
| one column | `cut -d, -f2` or `awk -F, '{print $2}'` |
| replace text | `sed 's/a/b/g'` |
| delete lines | `sed '/PAT/d'`, `sed 3d` |
| filter by a field | `awk '$3 == "X"'`, `awk -F, '$2 > 30'` |
| sum / average | `awk '{s+=$1} END {print s, s/NR}'` |
| count per key | `sort \| uniq -c` or awk `c[$k]++` |
| top N | `sort \| uniq -c \| sort -rn \| head -n N` |
| case / squeeze | `tr a-z A-Z` / `tr -s ' '` |

See also: `man grep`, `man sed`, `man awk` (gawk), linux_kata e05, e07-e09.
