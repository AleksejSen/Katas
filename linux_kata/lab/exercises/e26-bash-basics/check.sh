#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
cd "$P" || exit 1
T=$(mktemp -d) && chown student: "$T"
trap 'rm -rf "$T"' EXIT

run() {  # run <script> [args...] as student in ~/practice/e26 → $out $err $rc
    out=$(cd "$P" && sudo -u student -H bash "$@" 2>"$T/.err"); rc=$?
    err=$(cat "$T/.err")
}
expect() {  # expect <label> <rc> <stdout> [stderr-regex]
    local ok=1
    [[ $rc == "$2" ]] || ok=0
    [[ $3 == '*' || $out == "$3" ]] || ok=0
    [[ -z ${4:-} || $err =~ $4 ]] || ok=0
    (( ok )) && pass "$1" || fail "$1  (exit $rc, stdout: $(head -c 80 <<< "$out" | tr '\n' '|'), stderr: ${err:0:60})"
}

# 1 what.sh
mkdir -p "$T/w" && cd "$T/w" && : > empty && echo x > plain && printf '#!/bin/sh\n' > tool && chmod 755 tool \
    && ln -s plain lnk && ln -s nowhere broken && chown -R student: "$T/w"; cd "$P"
for c in "nope:missing" "lnk:symlink" "broken:symlink" ".:directory" "empty:empty file" "tool:executable file" "plain:file"; do
    run what.sh "$T/w/${c%%:*}"; expect "1 what.sh ${c%%:*} → ${c#*:}" 0 "${c#*:}"
done
run what.sh /dev/null; expect "1 what.sh /dev/null → other" 0 "other"
run what.sh;          expect "1 what.sh without argument: usage, exit 2" 2 '' 'usage'

# 2 compare.sh
run compare.sh 3 10;   expect "2 3 < 10 (numbers, not text!)" 0 "3 < 10"
run compare.sh 10 3;   expect "2 10 > 3" 0 "10 > 3"
run compare.sh -5 -5;  expect "2 -5 = -5" 0 "-5 = -5"
run compare.sh 4 x;    expect "2 not a number: exit 2" 2 '' 'not a number: x'
run compare.sh 4;      expect "2 one argument: usage, exit 2" 2 '' 'usage'

# 3 kind.sh
run kind.sh app.log app.log.3 backup.tar.gz site.tgz nginx.conf vars.yml .bashrc .app.conf README
expect "3 kind.sh with case" 0 $'app.log: log\napp.log.3: log\nbackup.tar.gz: archive\nsite.tgz: archive\nnginx.conf: config\nvars.yml: config\n.bashrc: hidden\n.app.conf: hidden\nREADME: other'
grep -qE '^\s*case\b' kind.sh && pass "3 uses case" || fail "3 uses case"

# 4 checkpw.sh
run checkpw.sh 'Secret123';   expect "4 good password" 0 "ok"
run checkpw.sh 'abc';         expect "4 short, no digit, no uppercase" 1 $'too short\nno digit\nno uppercase'
run checkpw.sh 'ALLCAPS 99X'; expect "4 no lowercase, contains a space" 1 $'no lowercase\ncontains a space'
run checkpw.sh '';            expect "4 empty" 1 "empty"

# 5 countdown.sh
run countdown.sh 3;  expect "5 countdown 3" 0 $'3\n2\n1\nliftoff'
run countdown.sh 0;  expect "5 countdown 0: usage" 2 '' 'usage'
run countdown.sh x;  expect "5 countdown x: usage" 2 '' 'usage'
grep -qE '\bwhile\b' countdown.sh && pass "5 uses while" || fail "5 uses while"

# 6 fizzbuzz.sh
run fizzbuzz.sh 15
expect "6 fizzbuzz 15" 0 "$(for ((i = 1; i <= 15; i++)); do if ((i % 15 == 0)); then echo FizzBuzz; elif ((i % 3 == 0)); then echo Fizz; elif ((i % 5 == 0)); then echo Buzz; else echo $i; fi; done)"
grep -qE 'for *\(\(' fizzbuzz.sh && pass "6 uses a C-style for loop" || fail "6 uses a C-style for loop: for ((...))"

# 7 sizes.sh
run sizes.sh data;     expect "7 regular files with sizes" 0 $'a.txt 6\nempty.log 0\nmy report.csv 100'
mkdir -p "$T/none/sub" && chown -R student: "$T/none"
run sizes.sh "$T/none"; expect "7 no regular files" 0 "no files"
run sizes.sh /nope;    expect "7 missing dir: exit 1" 1 '' 'not a directory'

# 8 hosts.sh
run hosts.sh hosts.txt; expect "8 read loop: skip, default port, stop at END" 0 $'web01:80\ndb01:5432\nbastion:22\ncache01:6379'
printf 'last 1' > "$T/h" && chown student: "$T/h"
run hosts.sh "$T/h";    expect "8 last line without newline" 0 "last:1"

# 9 retry.sh
rm -f .flaky
run retry.sh 5 ./flaky.sh 3; expect "9 succeeds on the 3rd attempt" 0 $'attempt 1\nattempt 2\nattempt 3\nok after 3'
rm -f .flaky
run retry.sh 2 ./flaky.sh 3; expect "9 gives up after 2" 1 $'attempt 1\nattempt 2\ngiving up after 2'
run retry.sh 3 true;         expect "9 works with any command" 0 $'attempt 1\nok after 1'
grep -qE '\buntil\b' retry.sh && pass "9 uses until" || fail "9 uses until"
rm -f .flaky

# 10 stats.sh
run stats.sh 4 8 15 16 23 42; expect "10 stats" 0 "count=6 sum=108 min=4 max=42 avg=18"
run stats.sh 7;               expect "10 one number" 0 "count=1 sum=7 min=7 max=7 avg=7"
run stats.sh;                 expect "10 no numbers: usage" 2 '' 'usage'
[[ $(grep -cE '^\s*(function\s+)?[a-z_]+\s*\(\)' stats.sh) -ge 3 ]] && grep -qE '\blocal\b' stats.sh \
    && pass "10 at least 3 functions with local variables" || fail "10 at least 3 functions with local variables"

# 11 sync.sh
echo new > "$T/src" && touch -d '1 hour ago' "$T/src" && chown student: "$T/src"
rm -f "$T/dst"
run sync.sh "$T/src" "$T/dst";  expect "11 missing DST: copied" 0 "copied"
[[ $(cat "$T/dst" 2>/dev/null) == new ]] && pass "11 DST has SRC's content" || fail "11 DST has SRC's content"
run sync.sh "$T/src" "$T/dst";  expect "11 DST not older: up to date" 0 "up to date"
echo newer > "$T/src" && touch "$T/src" && touch -d '1 day ago' "$T/dst"
run sync.sh "$T/src" "$T/dst";  expect "11 SRC newer: copied" 0 "copied"
[[ $(cat "$T/dst") == newer ]] && pass "11 DST updated" || fail "11 DST updated"
run sync.sh "$T/nope" "$T/dst"; expect "11 missing SRC: exit 1" 1 '' 'no such file'
run sync.sh "$T/src";           expect "11 one argument: usage, exit 2" 2 '' 'usage'
grep -q -- '-nt' sync.sh && pass "11 uses -nt" || fail "11 uses -nt"

# 12 ask.sh
out=$(cd "$P" && printf 'y\n' | sudo -u student bash ask.sh 2>/dev/null); rc=$?;  expect "12 y: yes" 0 "yes"
out=$(cd "$P" && printf 'Y\n' | sudo -u student bash ask.sh 2>/dev/null); rc=$?;  expect "12 Y: yes" 0 "yes"
out=$(cd "$P" && printf 'nah\n' | sudo -u student bash ask.sh 2>/dev/null); rc=$?; expect "12 other answer: no" 0 "no"
out=$(cd "$P" && sudo -u student bash ask.sh < /dev/null 2>/dev/null); rc=$?;     expect "12 end of input: no" 0 "no"
s=$SECONDS
out=$(cd "$P" && sleep 6 | sudo -u student bash ask.sh 2>/dev/null); rc=$?
(( SECONDS - s <= 7 )) && expect "12 no answer: no after the timeout" 0 "no" || fail "12 no answer: gives up after 3 seconds"
grep -qE 'read .*-t' ask.sh && pass "12 uses read -t" || fail "12 uses read -t"

finish
