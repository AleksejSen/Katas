#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
cd "$P" || exit 1
T=$(mktemp -d) && chown student: "$T" && chmod 700 "$T"
trap 'rm -rf "$T"' EXIT
# run as student, in the practice dir: run <script> [args] → sets $out $err $rc
run() {
    out=$(cd "$P" && sudo -u student -H TMPDIR="$T" "${ENVV[@]}" bash "$@" 2>"$T/.err"); rc=$?
    err=$(cat "$T/.err")
}
ENVV=(env)
expect() {  # expect <label> <want-rc> <want-out> [stderr-regex]
    local ok=1
    [[ $rc == "$2" ]] || ok=0
    [[ $3 == '*' || $out == "$3" ]] || ok=0
    [[ -z ${4:-} || $err =~ $4 ]] || ok=0
    (( ok )) && pass "$1" || fail "$1  (got exit $rc, stdout: ${out:0:80}, stderr: ${err:0:80})"
}
pct() { df --output=pcent "$1" | tail -n1 | tr -dc 0-9; }

# 1: disk-alert.sh
run disk-alert.sh -t 0 / /tmp
expect "1 -t 0: everything alerts, exit 1" 1 "$(printf 'ALERT / %s%%\nALERT /tmp %s%%' "$(pct /)" "$(pct /tmp)")"
run disk-alert.sh -t 101 /
expect "1 -t 101: OK, exit 0" 0 "OK / $(pct /)%"
run disk-alert.sh /
[[ $(pct /) -ge 90 ]] && w=1 || w=0
expect "1 default threshold 90" $w '*'
run disk-alert.sh -t 0 /nope
expect "1 unknown mount: exit 2, error on stderr" 2 '*' 'not found'
run disk-alert.sh -t abc /
expect "1 bad threshold: exit 2" 2 '' 'usage'
journalctl -q -t disk-alert -o cat 2>/dev/null | grep -qx "/ at $(pct /)%" \
    && pass "1 alerts go to the journal (tag disk-alert)" || fail "1 alerts go to the journal: '/ at N%' with tag disk-alert"

# 2: users.sh
run users.sh
expect "2 login users: name uid home, by uid" 0 "$(awk -F: '$3 >= 1000 && $3 < 60000 && $7 !~ /(nologin|false)$/ {print $1, $3, $6}' /etc/passwd | sort -k2,2n)"
grep -qE '\b(mapfile|readarray)\b' users.sh && pass "2 uses mapfile/readarray" || fail "2 uses mapfile/readarray"

# 3: svc-check.sh
run svc-check.sh cron kata-e28-broken kata-e28-idle kata-e28-nope
expect "3 states and exit = number of problems" 3 $'cron active\nkata-e28-broken failed\nkata-e28-idle inactive\nkata-e28-nope missing'
run svc-check.sh cron
expect "3 all fine: exit 0" 0 "cron active"

# 4: deploy.sh
rm -rf releases/* current .deploy.lock
run deploy.sh
expect "4 no -v: usage on stderr, exit 2" 2 '' 'usage'
run deploy.sh -v 9.9
expect "4 unknown release: exit 1" 1 '' 'no such release'
run deploy.sh -v 1.0
expect "4 deploy 1.0" 0 "deployed 1.0"
run deploy.sh -v 1.1
expect "4 deploy 1.1" 0 "deployed 1.1"
[[ -L current && $(cat current/VERSION 2>/dev/null) == 1.1 && -x current/bin/app ]] \
    && pass "4 current → releases/1.1" || fail "4 current is a symlink to releases/1.1"
[[ $(cat releases/1.0/VERSION 2>/dev/null) == 1.0 ]] && pass "4 releases/1.0 kept" || fail "4 releases/1.0 kept"
run deploy.sh -v 2.0
expect "4 mislabelled 2.0 is refused" 1 '' 'version'
[[ $(cat current/VERSION 2>/dev/null) == 1.1 && ! -e releases/2.0 ]] && pass "4 current unchanged after the refusal" || fail "4 current unchanged, no releases/2.0"
# lock + trap: a slow deploy in the background, a second one must be refused
( cd "$P" && sudo -u student -H TMPDIR="$T" DEPLOY_PAUSE=4 bash deploy.sh -v 1.0 >/dev/null 2>&1; true ) 2>/dev/null &
sleep 1.5
run deploy.sh -v 1.1
expect "4 second deploy while one runs: refused" 1 '' 'another deploy'
pkill -TERM -u student -f 'deploy.sh -v 1.0'
wait 2>/dev/null; sleep 0.5
[[ -z $(ls -A "$T" | grep -v '^\.err$') ]] && pass "4 temp dirs cleaned up, even after SIGTERM" || fail "4 temp dirs cleaned up, even after SIGTERM (left: $(ls "$T" | grep -v '^\.err$' | tr '\n' ' '))"
[[ $(cat current/VERSION 2>/dev/null) == 1.1 ]] && pass "4 killed deploy didn't touch current" || fail "4 killed deploy didn't touch current"
grep -qE '\bgetopts\b' deploy.sh && grep -qE '\bflock\b' deploy.sh && grep -qE '\btrap\b' deploy.sh \
    && pass "4 uses getopts, flock and trap" || fail "4 uses getopts, flock and trap"

# 5: prune.sh
B=$T/backups; mkdir -p "$B"
i=0; for f in "db 01.tar.gz" db-02.tar.gz db-03.tar.gz "db 04.tar.gz" db-05.tar.gz db-06.tar.gz; do
    i=$((i + 1)); touch -d "2024-01-0$i 12:00" "$B/$f"; done
touch -d 2023-01-01 "$B/notes.txt"; chown -R student: "$B"
run prune.sh -d "$B" -k 3 -n
expect "5 dry run lists the 3 oldest" 0 $'would delete db 01.tar.gz\nwould delete db-02.tar.gz\nwould delete db-03.tar.gz'
[[ $(ls "$B" | wc -l) == 7 ]] && pass "5 dry run deletes nothing" || fail "5 dry run deletes nothing"
run prune.sh -d "$B" -k 3
expect "5 deletes the 3 oldest" 0 $'deleted db 01.tar.gz\ndeleted db-02.tar.gz\ndeleted db-03.tar.gz'
[[ $(ls "$B" | sort | tr '\n' '|') == "db 04.tar.gz|db-05.tar.gz|db-06.tar.gz|notes.txt|" ]] \
    && pass "5 the 3 newest and notes.txt remain" || fail "5 the 3 newest and notes.txt remain"
run prune.sh -d "$B" -k x
expect "5 bad -k: exit 2" 2 '' 'usage'

# 5b: setconf.sh
mkdir -p "$T/conf" && chown student: "$T/conf"
C=$T/conf/app.conf
printf 'host=db01\nport=5432\n# port=1\nuser=shop\n' > "$C" && chmod 640 "$C" && chown student: "$C"
ino=$(stat -c %i "$C")
run setconf.sh "$C" port 6543
[[ $rc == 0 && $(cat "$C") == $'host=db01\nport=6543\n# port=1\nuser=shop' ]] \
    && pass "5b replaces only the KEY line" || fail "5b replaces only the KEY line (got: $(tr '\n' '|' < "$C"))"
[[ $(stat -c %i "$C") != "$ino" ]] && pass "5b file replaced by mv (new inode)" || fail "5b file replaced by mv (same inode: edited in place?)"
[[ $(stat -c %a "$C") == 640 ]] && pass "5b permissions kept" || fail "5b permissions kept (640)"
run setconf.sh "$C" timeout 30
[[ $(tail -n1 "$C") == timeout=30 && $(grep -c . "$C") == 5 ]] && pass "5b new KEY appended" || fail "5b new KEY appended"
[[ $(ls -A "$T/conf") == app.conf ]] && pass "5b no temporary files left" || fail "5b no temporary files left in the directory"
run setconf.sh "$T/conf/nope.conf" a 1;  expect "5b missing file: exit 1" 1 '' 'no such file'
run setconf.sh "$C" a;              expect "5b two arguments: usage, exit 2" 2 '' 'usage'
grep -qE '^\s*mv\b' setconf.sh && pass "5b uses mv" || fail "5b uses mv"

# 6: cron
crontab -l -u student 2>/dev/null | grep -qE '^\*/10 +\* +\* +\* +\* +.*disk-alert\.sh' \
    && pass "6 disk-alert.sh every 10 minutes in your crontab" || fail "6 disk-alert.sh every 10 minutes in your crontab"

# 7: shellcheck
bad=""
for s in disk-alert users svc-check deploy prune setconf; do
    shellcheck -S warning $s.sh &>/dev/null || bad+="$s.sh "
done
[[ -z $bad ]] && pass "7 shellcheck finds no warnings" || fail "7 shellcheck finds no warnings (check: $bad)"

finish
