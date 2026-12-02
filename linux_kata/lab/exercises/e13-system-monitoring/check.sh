#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

check_output q1  "$(uname -r)"                                     "1 kernel release"
check_output q2  "$(su student -c nproc)"                          "2 number of CPUs"
check_output q3  "$(free -m | awk '/^Mem:/ {print $2}')"           "3 total memory in MiB"
check_output q4  "$(df -T / | awk 'NR == 2 {print $2}')"           "4 filesystem type of /"
check_output q5  "$(du -sk "$P/data" | cut -f1)"                   "5 du of data/ in KiB"
check_output q6  $'db\nuploads\nlogs'                              "6 3 largest directories"
check_output q7  "$(. /etc/os-release && echo "$PRETTY_NAME")"     "7 OS name"

if pgrep -x reportgen >/dev/null; then
    check_output q8 "$(pgrep -x reportgen | sort -n)"              "8 reportgen PIDs"
elif [[ -s $A/q8 ]] && [[ $(wc -l < "$A/q8") == 3 ]]; then
    pass "8 reportgen PIDs (processes already stopped, 3 PIDs saved)"
else
    fail "8 reportgen PIDs"
fi
check_output q9  e13svc                                            "9 owner of cruncher"
top=$(ps -eo pid --sort=-%cpu --no-headers | head -n1 | tr -d ' ')
check_cmd    q10 "^[[:space:]]*($(pgrep -x cruncher)|$top)[[:space:]]*$" "10 PID using the most CPU"
check_output q11 "$(ps -o ppid= -C worker-a)"                      "11 PPID of worker-a"
n=$(pgrep -c -u e13svc)
check_cmd    q12 "^[[:space:]]*($n|$((n + 3)))[[:space:]]*$"       "12 number of e13svc processes"
rss=$(ps -o rss= -C memhog | tr -d ' ')
got=$(norm 2>/dev/null < "$A/q13")
if [[ $got =~ ^[0-9]+$ ]] && (( got > rss * 95 / 100 && got < rss * 105 / 100 )); then
    pass "13 memhog RSS"
else
    fail "13 memhog RSS in KiB"
fi

[[ $(ps -o ni= -C cruncher | tr -d ' ') == 15 ]] && pass "14 cruncher has nice 15" || fail "14 cruncher has nice 15"
pgrep -x reportgen >/dev/null && fail "15 reportgen processes stopped" || pass "15 reportgen processes stopped"
check_cmd    q16 '^[[:space:]]*T'                                  "16 paused cruncher shows STAT T"
[[ $(ps -o stat= -C cruncher | tr -d ' ') != T* ]] && pass "16 cruncher continued" || fail "16 cruncher continued (SIGCONT)"
check_output q17 /var/tmp/kata-e13/memhog.lock                     "17 file memhog holds open"

finish
