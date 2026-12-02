# Hints: CSV report

- Check every file exists **before** printing anything (a first loop).
- `-` as a file: `if [[ $f == - ]]; then f=/dev/stdin; fi`. Keep the name
  `-` for messages if you like; the checker only uses real files there.
- awk does most of the work. Pass all files to one awk and use `FILENAME`
  and `FNR` (line number within the current file):
  `awk -F, -v want="$region" '{ sub(/\r$/, "") } ...' "$@"`
- In awk: skip `/^date,/` and `/^$/`; bad if `NF != 4 || $4 !~ /^[0-9]+(\.[0-9]{1,2})?$/`;
  print bad rows with `print "bad row " FILENAME ":" FNR > "/dev/stderr"`.
- Sum per region with arrays: `n[$2]++; s[$2] += $4`. In `END`, print
  region lines, then sort them: pipe awk's region lines into
  `sort -k3,3nr`, and print the TOTAL line separately.
- Exit status 3: let awk `exit 3` in END when it saw bad rows, and take
  the status from `${PIPESTATUS[0]}` (or write the region lines to a temp
  file first).
