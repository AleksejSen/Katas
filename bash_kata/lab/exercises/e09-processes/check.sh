#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
cd "$P" || exit 1

ms() { date +%s%3N; }

check_script q1.sh $'running\n143' "1 alive, killed, status 143"
check_script q2.sh $'2\n0'         "2 exit statuses"
t=$(ms); check_script q3.sh $'Task 3 done\nTask 1 done\nTask 2 done\nAll done' "3 parallel tasks, then All done"
(( $(ms) - t < 4500 )) && pass "3 runs in parallel (~3 s)" || fail "3 runs in parallel (took $(( ($(ms) - t) / 1000 )) s)"
check_script q4.sh $'job1 3\njob2 0' "4 status of each job"
rm -f out/q5.path
check_script q5.sh working "5 prints working"
check_status q5.sh 1       "5 exits with 1"
f=$(cat out/q5.path 2>/dev/null)
if [[ -z $f ]]; then fail "5 temp file path in out/q5.path"
elif [[ -e $f ]]; then fail "5 temp file removed by the trap ($f still exists)"
else pass "5 temp file removed by the trap"; fi

if [[ -f q6.sh ]]; then
    tmp=$(mktemp)
    (cd "$P" && exec setpriv --reuid=student --regid=student --init-groups bash q6.sh) > "$tmp" 2>/dev/null </dev/null &
    pid=$!
    sleep 1
    kill -TERM "$pid" 2>/dev/null
    for _ in {1..20}; do kill -0 "$pid" 2>/dev/null || break; sleep 0.1; done
    if kill -0 "$pid" 2>/dev/null; then kill -9 "$pid"; fail "6 stops on SIGTERM"; status=x; else wait "$pid"; status=$?; fi
    [[ $(norm < "$tmp") == $'ready\nSignal received, cleaning up' ]] && pass "6 ready, then the trap message" || fail "6 ready, then the trap message"
    [[ $status == 130 ]] && pass "6 exit status 130" || fail "6 exit status 130 (got $status)"
    rm -f "$tmp"
else
    fail "6 missing q6.sh"
fi
pkill -u student -f "$P/q6.sh" 2>/dev/null

t=$(ms); check_script q7.sh "timed out" "7 time limit"
(( $(ms) - t < 3000 )) && pass "7 stopped after ~1 s" || fail "7 stopped after ~1 s"
check_uses q7.sh '\btimeout\b' "7 uses timeout"
check_script q8.sh $'1\n2\n3' "8 statuses in finishing order"
check_uses q8.sh 'wait +-n' "8 uses wait -n"
t=$(ms); check_script q9.sh "$(sed 's/^/processed /' items.txt | sort)" "9 all items processed"
el=$(( $(ms) - t ))
(( el >= 1500 && el < 3500 )) && pass "9 three at a time (~2 s)" || fail "9 three at a time (~2 s, took $((el / 1000)) s)"
check_script q10.sh $'1\n0' "10 found and killed by name"
check_uses q10.sh '\bpkill\b' "10 uses pkill"

finish
