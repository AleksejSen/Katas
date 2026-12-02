#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
cd "$P" || exit 1
body() { tail -n +2 employees.csv; }

check_output q1  "$(body | cut -d, -f1)"                            "1 names"
check_output q2  "$(body | cut -d, -f1,4)"                          "2 name,salary"
check_output q3  "$(body | cut -d, -f2 | sort -u)"                  "3 departments"
check_output q4  "$(body | cut -d, -f2 | sort | uniq -c | sort -rn)" "4 employees per department"
check_output q5  "$(body | sort -t, -k4,4nr | head -n3 | cut -d, -f1,4)" "5 top 3 salaries"
check_output q6  "$(body | sort -t, -k3,3 -k1,1)"                   "6 sorted by city, then name"
check_output q7  "$(cut -d: -f1,7 /etc/passwd)"                     "7 users and shells"
check_output q8  "$(sort -hr sizes.txt)"                            "8 sizes, largest first"
check_output q9  "$(sort -V versions.txt)"                          "9 versions in order"
check_output q10 "7 error"                                          "10 most common word"
check_output q11 "$(sort dupes.txt | uniq -d)"                      "11 duplicated lines"
check_output q12 "$(cut -c4-7 ids.txt | sort -u)"                   "12 distinct years"
if [[ -f employees.tsv ]] && cmp -s employees.tsv <(tr ',' '\t' < employees.csv); then
    pass "13 employees.tsv is TAB-separated"
else
    fail "13 employees.tsv is TAB-separated (header included)"
fi
check_output q14 "$(paste -d' ' first.txt last.txt)"               "14 first and last names joined"
check_output q15 "$(body | cut -d, -f4 | paste -sd+ | bc)"          "15 total payroll"
check_output q16 "$(column -t -s, employees.csv)"                 "16 employees as an aligned table"
check_output q17 "$(head -n1 employees.csv; body | sort -t, -k4,4n | head -n5)" "17 header + 5 lowest salaries"
check_output q18 "$(body | sort -t, -k5,5 | tail -n2 | cut -d, -f1,5)" "18 two newest hires"
check_output q19 "$(grep '^srv-173,' servers.csv | cut -d, -f10)"   "19 owner of srv-173"
check_output q20 "$(sort -M months.txt)"                          "20 months in calendar order"
check_output q21 "$(body | cut -d, -f2 | sort -u | paste -sd,)"     "21 departments on one line"
check_output q22 "$(body | sort -t, -k2,2 -k4,4nr)"                 "22 by department, then salary high to low"

finish
