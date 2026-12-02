# Hints: awk

1. `awk -F: '$3 >= 1000 && $3 < 65534 {print $1, $3}' /etc/passwd`
2. The default separator is fine for `ps` output. Use `NR > 1 && $3 > 10`.
3. `awk -F, 'NR > 1 {t += $4 * $5} END {print t}'`. Broken lines have
   empty fields, which count as 0, so they don't hurt.
4. An array indexed by region: `r[$2] += $4 * $5`, print it in `END`,
   then `| sort`. Skip broken lines (`NF == 5`), or one shows up as an
   empty region.
5. Sum the price and count the lines (only valid lines, `NF == 5`), then
   `printf "%.2f\n", sum / n`.
6. `NF != 5 {print NR": "$0}`. NR counts the header too, so the line number
   matches what `cat -n` shows.
7. Keep the max in a variable: `$4 > max {max = $4; p = $3}`.
8. `$2 == "North" {print $3, $4}`
9. `!seen[$3]++ {print $3}`. Skip the header and broken lines.
10. `{c[$1]++} END {for (ip in c) print ip, c[ip]}`, then `sort -k2,2nr | head -3`.
11. `{s += $10} END {print s}`
12. `BEGIN {FS = OFS = ","}`. Assigning to `$2` rebuilds the line with OFS.
13. `-F: '$7 == "/bin/bash" {print $1 ":" $6}'`
14. A flag: set it on `[database]`, clear it on the next `[`. Use
    `-F' *= *'` so `$2` is the value.
15. `awk -F, -v limit=20 'NR > 1 && $4 > limit {...}'`. Inside awk the
    variable has no `$`. (The broken line with an empty qty is not above 20.)
16. Like q4: an array keyed by user, `m[$1] += $6`, printed in `END`.
17. With the default separator, any run of spaces splits fields. `-F'\t'`
    splits on TABs only.
