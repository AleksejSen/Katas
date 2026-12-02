# CSV report: write report.sh

**Scenario:** finance drops a sales export into `~/practice/03/` every
week and wants a summary per region. The exports are messy: a header line,
Windows line endings sometimes, blank lines, and the odd broken row. Write
`~/practice/03/report.sh`.

Look at the data first: `head ~/practice/03/sales.csv`, `cat -A` shows the
hidden `\r` characters.

### What report.sh must do

Usage: `report.sh [-r REGION] FILE...`

Input files are CSV with the header `date,region,product,amount`. More than
one file may be given; treat them as one big data set. `-` as a file name
means **stdin**.

1. Ignore header lines (any line starting with `date,`), blank lines, and
   `\r` at line ends.
2. A row is **bad** if it does not have exactly 4 fields or if `amount` is
   not a number (digits with an optional `.` and up to 2 decimals). For
   each bad row print `bad row FILE:LINE` to **stderr** (LINE = line number
   in that file) and leave it out.
3. Print one line per region, **sorted by total, highest first**:
   `REGION  COUNT  TOTAL` formatted with `printf '%-8s %5d %10.2f\n'`.
4. Then a last line: `printf '%-8s %5d %10.2f\n' TOTAL <count> <sum>`.
5. With `-r REGION`, only rows of that region count (the report then has
   one region line and the TOTAL line).
6. Exit status: **0** if there were no bad rows, **3** if some rows were
   bad (the report is still printed). A missing file: `error: FILE not
   found` on stderr, exit 1, no report. No files: `usage:` line on stderr,
   exit 2.

Check with:

```bash
kata check 3
```
