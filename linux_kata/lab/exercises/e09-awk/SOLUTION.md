# Solution: awk

```bash
cd ~/practice/e09
A=~/answers/e09

awk -F: '$3 >= 1000 && $3 < 65534 {print $1, $3}' /etc/passwd          > $A/q1
awk 'NR > 1 && $3 > 10 {print $2, $11}' processes.txt                    > $A/q2
awk -F, 'NR > 1 {t += $4 * $5} END {print t}' sales.csv                 > $A/q3
awk -F, 'NR > 1 && NF == 5 {r[$2] += $4 * $5} END {for (k in r) print k, r[k]}' sales.csv | sort > $A/q4
awk -F, 'NR > 1 && NF == 5 {s += $5; n++} END {printf "%.2f\n", s / n}' sales.csv > $A/q5
awk -F, 'NF != 5 {print NR": "$0}' sales.csv                             > $A/q6
awk -F, 'NR > 1 && $4 > max {max = $4; p = $3} END {print p, max}' sales.csv > $A/q7
awk -F, '$2 == "North" && NF == 5 {print $3, $4}' sales.csv                         > $A/q8
awk -F, 'NR > 1 && NF == 5 && !seen[$3]++ {print $3}' sales.csv         > $A/q9
awk '{c[$1]++} END {for (ip in c) print ip, c[ip]}' access.log | sort -k2,2nr | head -n 3 > $A/q10
awk '{s += $10} END {print s}' access.log                                > $A/q11
awk 'BEGIN {FS = OFS = ","} NR > 1 {$2 = toupper($2); print}' sales.csv > $A/q12
awk -F: '$7 == "/bin/bash" {print $1 ":" $6}' /etc/passwd                > $A/q13
awk -F' *= *' '/^\[database\]/ {s = 1; next} /^\[/ {s = 0} s && $1 == "port" {print $2}' config.ini > $A/q14
awk -F, -v limit=20 'NR > 1 && $4 > limit {print $3, $4}' sales.csv     > $A/q15
awk 'NR > 1 {m[$1] += $6} END {for (u in m) print u, m[u]}' processes.txt | sort > $A/q16
awk -F'\t' '{print $3}' hosts.tsv                                        > $A/q17
```
