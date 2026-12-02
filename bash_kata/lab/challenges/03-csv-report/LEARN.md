# Learn: reports from messy CSV

Real data files are never clean. A report script has to decide, line by
line, what is data, what is noise, and what is broken, and tell the user
about the broken parts without failing the whole run.

---

## 1. Spotting the mess

```bash
head -n 5 sales.csv
cat -A week2.csv | head -n 3      # $ = line end, ^M = \r (Windows)
file week2.csv                    # "... with CRLF line terminators"
awk -F, '{print NF}' sales.csv | sort | uniq -c   # field counts per line
grep -n ',,' sales.csv            # empty fields, with line numbers
```

Fix line ends on the fly: `tr -d '\r'`, or in awk `sub(/\r$/, "")`. Don't
change the input files: reports should be read-only.

## 2. awk across several files

```bash
awk -F, '{ print FILENAME ":" FNR ": " $0 }' a.csv b.csv
```

| Variable | Meaning |
|----------|---------|
| `NR` | line number over all input |
| `FNR` | line number in the current file |
| `FILENAME` | current file name (`-` or empty for stdin) |
| `NF` | number of fields on this line |

`FNR == 1 { next }` skips the first line of **every** file; a header test
like `/^date,/ { next }` is safer when files may or may not have one.

## 3. Validating fields

```awk
NF != 4                                { bad("wrong field count"); next }
$4 !~ /^[0-9]+(\.[0-9]{1,2})?$/        { bad("bad amount"); next }
$1 !~ /^[0-9]{4}-[0-9]{2}-[0-9]{2}$/   { bad("bad date"); next }
```

Anchor regexes with `^...$`, or `12abc` matches `[0-9]+`.

Errors go to stderr, also from awk:

```awk
function bad(why) { print "bad row " FILENAME ":" FNR " (" why ")" > "/dev/stderr"; errors++ }
```

## 4. Grouping and sorting

```awk
{ n[$2]++; s[$2] += $4 }
END { for (r in n) printf "%-8s %5d %10.2f\n", r, n[r], s[r] }
```

`for (r in n)` has no defined order. Sort outside awk:

```bash
awk '...' | sort -k3,3nr          # by column 3, numeric, descending
```

Keep summary lines (TOTAL) out of the sort: write them to a separate
place, or tag them and handle them after sorting.

`printf` formats: `%-8s` = text, left-aligned in 8 columns; `%5d` =
integer, right-aligned in 5; `%10.2f` = number with 2 decimals in 10.

## 5. Exit statuses that mean something

| Status | Meaning here |
|--------|-------------|
| 0 | everything fine |
| 1 | could not run (missing file) |
| 2 | wrong usage |
| 3 | ran, but some input was bad |

A caller (cron, CI, another script) can then react:
`report.sh *.csv > report.txt || [[ $? == 3 ]] && mail -s "bad rows" ...`.

Getting the status of awk inside a pipeline: `${PIPESTATUS[0]}` right after
the pipeline, or write awk's output to a temp file and run awk on its own.

## 6. stdin as a file

The `-` convention: `cat -`, `tar -f -`, `report.sh -`. In a script:

```bash
[[ $f == - ]] && f=/dev/stdin
```

So `curl -s https://.../export.csv | report.sh -` works.

## Cheat sheet

| Want | Write |
|------|-------|
| see hidden characters | `cat -A file` |
| strip `\r` | `sub(/\r$/, "")` / `tr -d '\r'` |
| line number per file | `FNR`, `FILENAME` |
| field count | `NF` |
| number check | `$4 ~ /^[0-9]+(\.[0-9]{1,2})?$/` |
| awk to stderr | `print ... > "/dev/stderr"` |
| group sums | `s[$2] += $4` |
| aligned columns | `printf "%-8s %5d %10.2f\n"` |
| sort by numeric column desc | `sort -k3,3nr` |
