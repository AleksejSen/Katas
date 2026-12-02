#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
cd "$P" || exit 1

check_output q1  "$(awk -F: '$3 >= 1000 && $3 < 65534 {print $1, $3}' /etc/passwd)" "1 human users and UIDs"
check_output q2  $'901 php-fpm:\n1033 /usr/sbin/mysqld\n2210 ./crunch\n2400 /usr/bin/python3' "2 processes over 10% CPU"
check_output q3  "$(awk -F, 'NR > 1 {t += $4 * $5} END {print t}' sales.csv)"          "3 total revenue"
check_output q4  "$(awk -F, 'NR > 1 && NF == 5 {r[$2] += $4 * $5} END {for (k in r) print k, r[k]}' sales.csv | sort)" "4 revenue per region"
check_output q5  "$(awk -F, 'NR > 1 && NF == 5 {s += $5; n++} END {printf "%.2f\n", s / n}' sales.csv)" "5 average price"
check_output q6  $'7: 2024-05-03,North,widget\n24: 2024-05-12,East,,7'                  "6 broken lines with line numbers"
check_output q7  "$(awk -F, 'NR > 1 && $4 > max {max = $4; p = $3} END {print p, max}' sales.csv)" "7 biggest sale"
check_output q8  "$(awk -F, '$2 == "North" && NF == 5 {print $3, $4}' sales.csv)"     "8 North sales"
check_output q9  "$(awk -F, 'NR > 1 && NF == 5 && !seen[$3]++ {print $3}' sales.csv)" "9 products in order of first appearance"
check_output q10 "$(awk '{c[$1]++} END {for (ip in c) print ip, c[ip]}' access.log | sort -k2,2nr | head -n 3)" "10 top 3 IPs"
check_output q11 "$(awk '{s += $10} END {print s}' access.log)"                       "11 total bytes"
check_output q12 "$(awk 'BEGIN {FS = OFS = ","} NR > 1 {$2 = toupper($2); print}' sales.csv)" "12 regions upper-cased"
check_output q13 "$(awk -F: '$7 == "/bin/bash" {print $1 ":" $6}' /etc/passwd)"       "13 bash users and homes"
check_output q14 5432                                                                 "14 database port"
check_output q15 "$(awk -F, 'NR > 1 && NF == 5 && $4 > 20 {print $3, $4}' sales.csv)" "15 sales above the limit"
check_output q16 "$(awk 'NR > 1 {m[$1] += $6} END {for (u in m) print u, m[u]}' processes.txt | sort)" "16 RSS per user"
check_output q17 $'front end web server\nfront end web server (spare)\nmain PostgreSQL primary' "17 TSV descriptions"

finish
