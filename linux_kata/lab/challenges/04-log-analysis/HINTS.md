# Hints: log analysis

Build pipelines **one stage at a time**. Add `| head` while you experiment.

1. The IP is field 1: `awk '{print $1}'`. Then the famous combo:
   `sort | uniq -c | sort -rn | head -5`. Finally print only the IP column.
2. `sort -u | wc -l` (or `sort | uniq | wc -l`).
3. The status code is field 9 in this format. `awk '$9 == 404'` filters lines.
4. The path is field 7. Strip the query string with `cut -d'?' -f1`
   or `sed 's/?.*//'`.
5. The time looks like `[14/Mar/2024:10:23:45`. `grep -c ':10:[0-9][0-9]:[0-9][0-9] '`
   or awk on field 4.
6. awk can compare numbers: `$9 >= 500 && $9 <= 599`.
7. `grep 'Failed password'`, then pull out the IP after the word `from`.
   `grep -oE 'from [0-9.]+'`, or awk printing the field **before** `port`
   (`$(NF-3)`). Count, filter `>= 10` with awk, keep the IP column.
