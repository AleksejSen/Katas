# Hints: cut, sort, uniq

Start every CSV answer with `tail -n +2 employees.csv | ...` to drop the header.

1. `cut -d, -f1`
2. `cut -d, -f1,4`
3. `cut` the column, then `sort -u`.
4. `cut ... | sort | uniq -c | sort -rn`
5. Sort by field 4 numerically, highest first: `sort -t, -k4,4nr`. Then
   `head -n 3` and `cut`.
6. Two keys: `-k3,3 -k1,1`.
7. `cut -d: -f1,7 /etc/passwd`
8. `sort -h` understands K, M, G. Reverse it.
9. `sort -V`
10. Lower-case first (`tr 'A-Z' 'a-z'`), then the top-N pattern. Keep only
    the first line (`head -n1`).
11. `sort | uniq -d`
12. `cut -c4-7 | sort -u`
13. `tr ',' '\t' < employees.csv > employees.tsv`
14. `paste -d' '`
15. Cut the salary column, `paste -sd+` turns it into `a+b+c...`, and `bc`
    computes it.
