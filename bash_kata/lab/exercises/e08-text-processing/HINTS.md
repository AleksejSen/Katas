# Hints: text processing

1. `grep -w ERROR app.log` matches `ERROR` as a word, so `ERRORS` is out,
   but the line with "not an ERROR line" still has the word. Match the
   **level field**: `grep -E '^[^ ]+ [^ ]+ ERROR '` or awk `$3 == "ERROR"`.
   Count with `grep -c` or `wc -l`.
2. `grep -ci warn app.log`
3. `sed -e 's/localhost/db.internal/g' -e '/^#/d' -e '/^$/d' app.conf`
4. `sed 3d app.conf`
5. `tail -n +2 people.csv | cut -d, -f1`, or `awk -F, 'NR > 1 {print $1}'`
6. `awk -F, 'NR > 1 && $2 > 30 {print $1, $3}' people.csv`
7. `awk -F, 'NR > 1 {s += $4; n++} END {print s; printf "%.2f\n", s/n}'`
8. `cut -d, -f3 | sort | uniq -c` gives `count city`. Swap with awk and
   sort: `sort -k2,2nr -k1,1`.
9. `awk '{print $1}' access.log | sort | uniq -c | sort -rn | head -3`,
   then squeeze the leading spaces: `awk '{print $1, $2}'`.
10. `tr 'A-Z' 'a-z' | tr -s ' .,;:!?' '\n'` gives one word per line. Then
    `sort | uniq -c | sort -k1,1nr -k2,2`, and print `word count`.
11. awk `$3 == "ERROR" {print $2}`, then `sort -u`.
12. `awk '{c[$9]++} END {for (s in c) print s ": " c[s]}' | sort`
