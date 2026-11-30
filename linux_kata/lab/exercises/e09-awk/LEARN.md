# Learn: awk

awk reads input **line by line** (each line is a *record*), splits every
line into **fields**, and runs `pattern { action }` rules on it. It does
what `cut`, `grep`, `sed`, `wc` and a calculator do, all in one tool, and
adds variables, arrays and arithmetic.

```bash
awk 'PATTERN { ACTION }' file
cmd | awk '{ print $1 }'
```

- No pattern: the action runs on **every** line.
- No action: matching lines are **printed**.

---

## 1. Fields and built-in variables

| Variable | Meaning |
|----------|---------|
| `$0` | the whole line |
| `$1`, `$2` ... | field 1, 2, ... |
| `$NF` | the **last** field (`$(NF-1)`: second to last) |
| `NF` | number of fields on this line |
| `NR` | line number (counted over all input) |
| `FNR` | line number within the current file |
| `FILENAME` | the current file name |
| `FS` | input field separator (default: any run of blanks) |
| `OFS` | output field separator (default: one space) |
| `RS` / `ORS` | record separator in / out (default: newline) |

```bash
awk '{print $1}' f                 # first column (any whitespace separates)
awk '{print $1, $3}' f             # comma = OFS (space) between them
awk '{print $1 $3}' f              # no comma = glued together
awk '{print $NF}' f                # last column
awk '{print NR": "$0}' f           # number the lines
awk 'END {print NR}' f             # count lines (like wc -l)
awk '{print NF}' f                 # number of fields per line
```

### Field separator: `-F`

```bash
awk -F: '{print $1}' /etc/passwd           # colon-separated
awk -F, '{print $2}' data.csv              # CSV (simple CSV only, no quoted commas)
awk -F'\t' '{print $3}' data.tsv           # TAB
awk -F' *= *' '{print $2}' app.ini         # a regex: "=" with optional spaces around it
awk 'BEGIN {FS=","; OFS=","} {...}' f      # set both in BEGIN
```

The default `FS` is special: leading blanks are ignored and **any run** of
spaces/tabs separates fields. That is why awk is perfect for `ps`, `ls -l`,
`df` and `ss` output, where `cut` struggles.

## 2. Patterns

```bash
awk '/ERROR/' f                       # lines matching a regex (like grep)
awk '!/DEBUG/' f                      # lines NOT matching
awk '$3 > 10' f                       # numeric comparison on a field
awk '$1 == "root"' f                  # string equality
awk '$7 ~ /bash$/' f                  # field matches a regex
awk '$7 !~ /nologin|false/' f         # field does not match
awk 'NR > 1' f                        # skip the header
awk 'NR >= 10 && NR <= 20' f          # a range of line numbers
awk 'NF != 5' f                       # lines without exactly 5 fields
awk '/start/,/end/' f                 # range: from start to end
awk 'length($0) > 80' f               # long lines
awk -F: '$3 >= 1000 && $3 < 65534 {print $1}' /etc/passwd   # human users
```

Operators: `== != < <= > >=`, `~ !~` (regex match), `&& || !`.

## 3. BEGIN and END

`BEGIN { }` runs **before** the first line, `END { }` **after** the last.

```bash
awk 'BEGIN {print "user shell"} -F: {print $1, $7}'     # header (wrong: -F must come first)
awk -F: 'BEGIN {print "user shell"} {print $1, $7}' /etc/passwd
awk '{s += $5} END {print s}' f                 # sum column 5
awk '{s += $5} END {print s / NR}' f            # average
awk 'NR == 1 || $3 > max {max = $3; l = $0} END {print l}' f   # line with the max value
```

## 4. Variables, arithmetic, strings

Variables need no declaration. They start as `0` / `""`.

```bash
awk '{total += $4 * $5} END {print total}' f    # + - * / % ^, += -= ++ --
awk '{print $1, $2 * 1.25}' f                   # computed column
awk -v limit=100 '$3 > limit' f                 # pass a shell value in with -v
awk -v user="$USER" '$1 == user' f
```

String functions:

| Function | Returns |
|----------|---------|
| `length(s)` | length |
| `toupper(s)` / `tolower(s)` | case conversion |
| `substr(s, start, len)` | part of a string (starts at 1) |
| `index(s, t)` | position of t in s (0 = not found) |
| `split(s, arr, sep)` | split s into arr, returns the count |
| `sub(/re/, "new", target)` | replace the first match (in $0 if no target) |
| `gsub(/re/, "new", target)` | replace all matches, returns the count |
| `match(s, /re/)` | position of the match, sets RSTART/RLENGTH |
| `sprintf(fmt, ...)` | formatted string |

```bash
awk '{gsub(/http:/, "https:"); print}' f
awk -F, '{print toupper($2)}' f
awk '{print substr($0, 1, 10)}' f
```

### Changing a field rebuilds the line with OFS

```bash
awk 'BEGIN {FS = OFS = ","} NR > 1 {$2 = toupper($2); print}' sales.csv
awk '{$1 = ""; print}' f            # drop the first field (leaves a leading space)
awk '{$1 = $1; print}' f            # normalise whitespace (rebuild with OFS)
```

## 5. printf: formatted output

```bash
awk '{printf "%-10s %8.2f\n", $1, $2}' f
```

| Format | Meaning |
|--------|---------|
| `%s` | string (`%-10s` = left-aligned in 10 chars) |
| `%d` | integer (`%5d` = right-aligned in 5) |
| `%f` | float (`%.2f` = 2 decimals) |
| `%x` | hex |
| `%%` | a literal % |

`printf` doesn't add a newline: write `\n` yourself.

## 6. Arrays: grouping and counting

awk arrays are **associative** (keys are strings), which makes "per X"
reports easy.

```bash
awk '{count[$1]++} END {for (k in count) print k, count[k]}' access.log      # requests per IP
awk -F, 'NR>1 {sum[$2] += $4*$5} END {for (r in sum) print r, sum[r]}' sales.csv  # revenue per region
awk '!seen[$0]++' f            # remove duplicate lines, keeping the first-seen order
awk -F, '!seen[$3]++ {print $3}' f   # distinct values of column 3, in order of appearance
awk '{a[NR] = $0} END {for (i = NR; i > 0; i--) print a[i]}' f   # reverse (like tac)
```

`for (k in arr)` returns the keys in **no particular order**, so pipe the
output through `sort`:

```bash
awk '{c[$1]++} END {for (ip in c) print c[ip], ip}' access.log | sort -rn | head -3
```

How `!seen[$0]++` works: `seen[$0]` is 0 (false) the first time a line
appears, so `!0` is true and the line is printed. Then `++` makes it 1, so
later copies are false.

## 7. Control flow

```bash
awk '{ if ($3 > 90) print $1, "HIGH"; else if ($3 > 50) print $1, "mid"; else print $1, "low" }' f
awk '{ for (i = NF; i > 0; i--) printf "%s ", $i; print "" }' f    # reverse the fields
awk '/^\[database\]/ {s = 1; next} /^\[/ {s = 0} s && /^port/' config.ini   # a state flag
```

`next` skips to the next line. `exit` stops reading (END still runs).

## 8. Real admin one-liners

```bash
df -h | awk 'NR > 1 && $5+0 > 80 {print $6, $5}'             # filesystems over 80% full
ps aux | awk '$3 > 10 {print $2, $11}'                       # PIDs using >10% CPU
ps aux | awk '{mem[$1] += $6} END {for (u in mem) print u, mem[u]/1024 " MB"}'   # RSS per user
ss -tn | awk 'NR>1 {split($5, a, ":"); print a[1]}' | sort | uniq -c | sort -rn  # connections per peer
awk -F: '$3 == 0 {print $1}' /etc/passwd                     # all UID-0 accounts
awk '{s += $10} END {printf "%.1f MB\n", s/1024/1024}' access.log   # traffic
du -k * | awk '{s += $1} END {print s " KB"}'
awk 'END {print NR}' *.log           # total lines in all logs
```

## Cheat sheet

**Structure**

| Part | Does |
|---|---|
| `awk -F: '...' f` | field separator `:` |
| `-v x=1` | pass a variable |
| `BEGIN{...}` | before the input |
| `/re/ {...}` | lines matching re |
| `$3>5 && /re/ {...}` | combined condition |
| `END{...}` | after the input |

**Variables**

| Name | Is |
|---|---|
| `$0` | whole line |
| `$1` / `$NF` | first / last field |
| `NF` | number of fields |
| `NR` | line number (all files) |
| `FNR` | line number in this file |
| `FS` / `OFS` | input / output separator |

**Statements and functions**

| Code | Does |
|---|---|
| `print a, b` | print, joined by OFS |
| `printf "%-8s %.2f\n", a, b` | formatted |
| `~` / `!~` | matches / not matches regex |
| `length` `substr` `split` | string functions |
| `sub` / `gsub` | replace first / all |
| `toupper` `sprintf` | case, format to string |
| `next` / `exit` | skip line / stop |

**Idioms**

| Code | Does |
|---|---|
| `c[$1]++` ... `END{for(k in c) print k, c[k]}` | count by key |
| `!seen[$0]++` | remove duplicates, keep order |
| `{s+=$2} END{print s}` | sum a column |
