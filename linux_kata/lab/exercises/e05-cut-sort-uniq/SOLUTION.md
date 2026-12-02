# Solution: cut, sort, uniq

```bash
cd ~/practice/e05
A=~/answers/e05

tail -n +2 employees.csv | cut -d, -f1                      > $A/q1
tail -n +2 employees.csv | cut -d, -f1,4                    > $A/q2
tail -n +2 employees.csv | cut -d, -f2 | sort -u            > $A/q3
tail -n +2 employees.csv | cut -d, -f2 | sort | uniq -c | sort -rn > $A/q4
tail -n +2 employees.csv | sort -t, -k4,4nr | head -n 3 | cut -d, -f1,4 > $A/q5
tail -n +2 employees.csv | sort -t, -k3,3 -k1,1             > $A/q6
cut -d: -f1,7 /etc/passwd                                   > $A/q7
sort -hr sizes.txt                                          > $A/q8
sort -V versions.txt                                        > $A/q9
tr 'A-Z' 'a-z' < words.txt | sort | uniq -c | sort -rn | head -n 1 > $A/q10
sort dupes.txt | uniq -d                                    > $A/q11
cut -c4-7 ids.txt | sort -u                                 > $A/q12
tr ',' '\t' < employees.csv > employees.tsv
paste -d' ' first.txt last.txt                              > $A/q14
tail -n +2 employees.csv | cut -d, -f4 | paste -sd+ | bc    > $A/q15
column -t -s, employees.csv                                 > $A/q16
(head -n1 employees.csv; tail -n +2 employees.csv | sort -t, -k4,4n | head -n5) > $A/q17
tail -n +2 employees.csv | sort -t, -k5,5 | tail -n2 | cut -d, -f1,5 > $A/q18
column -t -s, servers.csv | less -S     # /srv-173, then → to the owner column
echo <owner> > $A/q19
sort -M months.txt                                          > $A/q20
tail -n +2 employees.csv | cut -d, -f2 | sort -u | paste -sd, > $A/q21
tail -n +2 employees.csv | sort -t, -k2,2 -k4,4nr           > $A/q22                   # check: grep '^srv-173,' servers.csv | cut -d, -f10
```
