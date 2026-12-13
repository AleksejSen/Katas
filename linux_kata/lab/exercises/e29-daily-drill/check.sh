#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
source "$STATE/vars"
O=$STATE/orig                      # the practice files as setup made them
LG=$STATE/log                      # the web logs as setup made them
T=$(mktemp -d) && chown student: "$T"
trap 'rm -rf "$T"' EXIT
cd "$P" || exit 1
as_student() { sudo -u student -H "$@"; }

# check_paths <answer-file> <expected-paths> <label>: order and ./ or full-path prefixes do not matter
check_paths() {
    local file=$A/$1
    if [[ ! -f $file ]]; then fail "$3  (missing ~/answers/$EX/$1)"; return; fi
    if [[ "$(sed -E "s#^(\./|$P/|~/practice/$EX/)##" "$file" | norm | sort)" == "$(printf '%s\n' "$2" | norm | sort)" ]]; then
        pass "$3"
    else
        fail "$3  (~/answers/$EX/$1 is not right yet)"
    fi
}

echo "1. Files and navigation"
ok test -d work/src -a -d work/docs -a -d work/backup                 -- "1 work/src, work/docs, work/backup"
if [[ -d work/src/project ]] && diff <(cd work/src && find project -printf '%P %y %s %m %T@\n' | sort) "$STATE/project.manifest" >/dev/null; then
    pass "2 work/src/project is a copy with permissions and timestamps"
else
    fail "2 work/src/project is a copy with permissions and timestamps (cp -a)"
fi
[[ -L work/current && $(readlink -f work/current) == "$P/work/src/project" ]] \
    && pass "3 work/current → work/src/project" || fail "3 symbolic link work/current → work/src/project"
check_output q4 ".env"                                                  "4 hidden file"

echo "2. Viewing files"
check_output q5 "$(wc -l < "$LG/access.log")"                           "5 lines in access.log"
check_output q6 "$(tail -n 20 "$LG/access.log")"                        "6 last 20 lines"
check_output q7 "$(sed -n '50,60p' "$LG/access.log")"                   "7 lines 50-60"
check_output q8 "$(grep -n $'\r' "$O/config/app.conf" | cut -d: -f1)"   "8 line with a Windows line ending"
if [[ -f $A/q83 ]] && grep -q '^@@' "$A/q83" \
    && cp "$O/config/site.conf" "$T/site.conf" \
    && TMPDIR=$T patch -s "$T/site.conf" < "$A/q83" &>/dev/null \
    && cmp -s "$T/site.conf" "$O/config/site.conf.new"; then
    pass "83 unified diff of site.conf and site.conf.new"
else
    fail "83 unified diff of site.conf and site.conf.new  (~/answers/$EX/q83 is not right yet)"
fi
ok cmp -s config/site.conf "$O/config/site.conf.new"                    -- "84 patch applied to config/site.conf"

echo "3. find"
cd "$O"
check_paths q9  "$(find project -type f -size +1M)"                     "9 files larger than 1 MiB"
check_paths q10 "$(find project -name '*.log' -mtime +30)"              "10 .log files older than 30 days"
check_paths q11 "$(find project -type f -printf '%T@ %p\n' | sort -n | tail -n1 | cut -d' ' -f2)" "11 newest file"
cd "$P"
if [[ -z $(find project -type f -empty) && $(find project -type f | wc -l) == $(find "$O/project" -type f ! -empty | wc -l) ]]; then
    pass "12 empty files deleted, other files kept"
else
    fail "12 delete the empty files under project/ (and only those)"
fi
want=$(cd "$O" && find project -name '*.conf' -printf '%f\n' | sort)
got=$(cd work/backup 2>/dev/null && ls -- *.conf 2>/dev/null | sort)
[[ -n $got && $got == "$want" ]] && pass "13 .conf files copied to work/backup" || fail "13 copy the .conf files to work/backup/"

echo "4. grep"
check_output q14 "$(grep -c ERROR "$O/logs/app.log")"                   "14 ERROR lines"
check_output q15 "$(grep -i timeout "$O/logs/app.log")"                 "15 timeout lines (any case)"
check_paths  q16 "$(cd "$O" && grep -rl db_password project)"          "16 files with db_password"
check_output q17 "$(grep -A2 FATAL "$O/logs/app.log")"                  "17 FATAL and 2 lines after"
check_output q18 "$(grep -oE '[[:alnum:]._-]+@[[:alnum:].-]+' "$O/logs/app.log" | sort -u)" "18 unique e-mail addresses"
FW=$O/data/firewall.log
check_output q80 "$(grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' "$FW" | sort -u)" "80 all IPv4 addresses"
check_output q81 "$(grep BLOCK "$FW" | grep -oE 'SRC=[0-9.]+' | cut -d= -f2 | sort | uniq -c | sort -rn | head -n3)" "81 top 3 blocked sources"
check_output q82 "$(grep -cwF 10.0.0.4 "$FW")"                         "82 lines with exactly 10.0.0.4"

echo "5. Columns, sorting and counting"
check_output q19 "$(tail -n +2 "$O/data/sales.csv" | cut -d, -f2 | sort -u | tr a-z A-Z)" "19 regions in uppercase"
check_output q20 "$(cut -d' ' -f1 "$LG/access.log" | sort | uniq -c | sort -rn | head -n5)" "20 top 5 IPs"
check_output q21 "$(tail -n +2 "$O/data/sales.csv" | sort -t, -k4,4nr | head -n3)" "21 3 rows with the highest qty"
check_output q22 "$(grep ' down$' "$O/data/inventory.txt")"             "22 hosts that are down"
check_output q85 "$(tail -n +2 "$O/data/sales.csv" | cut -d, -f4 | paste -sd+ | bc)" "85 total qty"
check_output q86 "$(tail -n +2 "$O/data/sales.csv" | cut -d, -f1 | sort | uniq -u)" "86 dates in only one row"
check_output q87 "$(head -n 1 "$O/data/sales.csv"; tail -n +2 "$O/data/sales.csv" | sort -t, -k2,2 -k4,4nr)" "87 sorted by region and qty, header on top"
check_output q88 "$(cut -d, -f2- "$O/data/sales.csv")"                 "88 sales.csv without the date column"

echo "6. sed"
conf_clean=$(grep -v '^#' "$O/config/app.conf" | grep -v '^$')
if [[ -f $A/q23 && "$(squeeze < "$A/q23")" == "$(squeeze <<< "${conf_clean//localhost/db.internal}")" ]]; then
    pass "23 app.conf without comments and empty lines"
else
    check_output q23 "$conf_clean"                                      "23 app.conf without comments and empty lines"
fi
nloc=$(grep -o localhost "$O/config/app.conf" | wc -l)
if ! grep -q localhost config/app.conf && [[ $(grep -o db.internal config/app.conf | wc -l) == "$nloc" ]] \
    && cmp -s config/app.conf.bak "$O/config/app.conf"; then
    pass "24 localhost → db.internal, backup in app.conf.bak"
else
    fail "24 localhost → db.internal in place, original in config/app.conf.bak"
fi
check_output q25 "$(sed -nE 's/^[0-9-]+ ([0-9:]+) ERROR \[[a-z]+\] (.*)$/\1 \2/p' "$O/logs/app.log")" "25 time and message of ERROR lines"

echo "7. awk"
check_output q26 "$(tail -n +2 "$O/data/sales.csv" | awk -F, '{s[$2] += $4 * $5} END {for (r in s) print r, s[r]}' | sort)" "26 revenue for each region"
check_output q27 "$(awk '{s += $10} END {print s}' "$LG/access.log")"   "27 total bytes"
check_output q28 "$(awk '$9 == 500 {print $1, $7}' "$LG/access.log")"   "28 IP and path of status 500"

echo "8. Pipes and redirection"
check_output q29 "$(bash "$O/bin/report.sh" 2>/dev/null)"              "29 standard output"
if [[ -f $A/q29.err && "$(norm < "$A/q29.err")" == "$(bash "$O/bin/report.sh" 2>&1 >/dev/null | norm)" ]]; then
    pass "29 error output in q29.err"
else
    fail "29 error output in ~/answers/e29/q29.err"
fi
check_output q30 "$(bash "$O/bin/report.sh" 2>&1)"                     "30 both outputs in one file"
check_output q31 "$(bash "$O/bin/report.sh" 2>&1 >/dev/null | wc -l)"   "31 number of error lines"

echo "9. Archives"
list=$(tar -tzf work/backup/project.tar.gz 2>/dev/null | sed 's#^\./##')
if grep -q '^project/config/db.conf$' <<< "$list" && ! grep -q '\.log$' <<< "$list"; then
    pass "32 project.tar.gz without *.log"
else
    fail "32 work/backup/project.tar.gz of project/ without *.log"
fi
check_output q33 "$(tar -tzf "$O/archives/release.tar.gz")"             "33 files in release.tar.gz"
[[ "$(cd work 2>/dev/null && find release -type f 2>/dev/null)" == release/VERSION ]] \
    && pass "34 only release/VERSION extracted" || fail "34 extract only release/VERSION into work/"
check_output q34 "$VERSION"                                             "34 the version"
unzip -Z1 work/docs.zip 2>/dev/null | grep -q 'docs/index\.md$' \
    && pass "35 work/docs.zip contains the docs" || fail "35 work/docs.zip from project/docs/"

echo "10. Users, groups and permissions"
ok getent group webdev                                                  -- "36 group webdev"
[[ $(getent passwd maria | cut -d: -f6,7) == /home/maria:/bin/bash && -d /home/maria ]] \
    && pass "37 maria: home and /bin/bash" || fail "37 maria with home /home/maria and shell /bin/bash"
id -nG maria 2>/dev/null | grep -qw webdev && pass "37 maria in webdev" || fail "37 maria in webdev"
read -r _ st _ _ max _ < <(passwd -S maria 2>/dev/null)
[[ $st == P ]] && pass "37 maria has a password" || fail "37 maria has a password"
[[ $max == 90 ]] && pass "37 password expires after 90 days" || fail "37 maria's password expires after max. 90 days"
g=$(id -nG tom 2>/dev/null)
[[ $g =~ (^| )webdev( |$) && $g =~ (^| )adm( |$) && $g =~ (^| )users( |$) ]] \
    && pass "38 tom in webdev, adm and users" || fail "38 tom in webdev and adm, and still in users"
! id intern29 &>/dev/null && [[ ! -d /home/intern29 ]] \
    && pass "39 intern29 and the home directory deleted" || fail "39 delete intern29 and /home/intern29"
[[ $(passwd -S contractor 2>/dev/null | cut -d' ' -f2) == L ]] && pass "40 contractor locked" || fail "40 lock contractor (and keep the account)"
[[ $(stat -c '%U:%G %a' /srv/webshare 2>/dev/null) == "maria:webdev 2770" ]] \
    && pass "41 /srv/webshare maria:webdev 2770" || fail "41 /srv/webshare owner maria, group webdev, mode 2770"
[[ $(stat -c %a project/bin/deploy.sh 2>/dev/null) == 750 ]] && pass "42 deploy.sh rwxr-x---" || fail "42 deploy.sh rwxr-x---"

echo "11. Processes and the system"
check_output q43 "$(cat "$STATE/leak.pid")"                             "43 PID of the largest process"
! pgrep -x kata-leak >/dev/null && pass "44 process stopped" || fail "44 stop the process"
check_sorted q45 "$(du -sh project/* | sort -rh)"                       "45 disk usage of each item"
check_output q46 "$(nproc)"                                             "46 number of CPUs"

echo "12. Services and logs"
[[ $(systemctl is-enabled kata-e29-api 2>/dev/null) == enabled ]] && pass "47 kata-e29-api enabled" || fail "47 enable kata-e29-api"
systemctl is-active -q kata-e29-api && pass "47 kata-e29-api still runs" || fail "47 kata-e29-api must run"
check_output q48 "$(journalctl -u kata-e29-api -p err -o cat | wc -l)"  "48 messages with priority err or higher"
check_output q49 "CRIT disk quota exceeded for tenant $CRIT"            "49 the crit message"
check_output q50 "$(zcat "$LG/access.log.2.gz" | awk '$9 == 404' | wc -l)" "50 404 requests in access.log.2.gz"
check_output q51 "$(zcat -f "$LG"/access.log* | cut -d' ' -f1 | sort | uniq -c | sort -rn | head -n1 | awk '{print $2}')" "51 top IP in all logs"
check_output q52 "$(grep -c '^2026/12/08 10:' "$LG/error.log")"         "52 error.log lines from 10:00 to 10:59"
check_output q53 "$CODE"                                                "53 DEPLOY-CODE"

echo "13. Network"
check_cmd q54 '^192\.168\.29\.1(/24)?$'                                 "54 IPv4 address on 192.168.29.0/24"
check_output q55 "$(ip route show default | awk '{print $3; exit}')"    "55 default gateway"
check_cmd q56 '3 packets transmitted, 3 received, 0% packet loss'       "56 3 pings to web02"
check_output q57 "$PORT"                                                "57 port of kata-api"
check_output q58 "$(systemctl show -p MainPID --value kata-e29-api)"    "58 PID on that port"
check_output q59 "status: ok (token $TOKEN)"                            "59 body of /status"
check_output q60 "$HDR"                                                 "60 X-Kata-Token"
check_output q61 "403"                                                  "61 status code of /admin"
check_output q62 "deploy accepted: version=2.4.1 ticket=$TICKET"        "62 POST to /deploy"
check_output q63 "kata-sync"                                            "63 program connected to web02"
check_output q64 "$DBPORT"                                              "64 remote port"
check_sorted q65 "$(printf '%s\n' 22 8080 "$DBPORT")"                   "65 open ports on web02"

echo "14. SSH, scp and rsync"
H=/home/student/.ssh
[[ -f $H/id_ed25519 && $(head -c 30 $H/id_ed25519.pub 2>/dev/null) == ssh-ed25519* ]] \
    && pass "66 ed25519 key pair" || fail "66 ed25519 key pair in ~/.ssh/id_ed25519"
grep -q 'student@e29$' $H/id_ed25519.pub 2>/dev/null && pass "66 comment student@e29" || fail "66 comment student@e29"
pub=$(awk '{print $2}' $H/id_ed25519.pub 2>/dev/null)
[[ -n $pub ]] && grep -qF "$pub" /home/ops/.ssh/authorized_keys 2>/dev/null \
    && pass "67 key in ops's authorized_keys" || fail "67 install your key for ops@web02"
cfg=$(as_student ssh -G web 2>/dev/null)
grep -qE '^hostname (web02|192\.168\.29\.2)$' <<< "$cfg" && grep -qx 'user ops' <<< "$cfg" \
    && grep -qE '^identityfile (~|/home/student)/\.ssh/id_ed25519$' <<< "$cfg" \
    && pass "68 Host web: web02, ops, id_ed25519" || fail "68 Host web in ~/.ssh/config (HostName, User, IdentityFile)"
as_student ssh -o BatchMode=yes -o ConnectTimeout=5 web true &>/dev/null \
    && pass "68 'ssh web' works without a password" || fail "68 'ssh web' works without a password"
check_cmd q69 '^192\.168\.29\.1 [0-9]+ 192\.168\.29\.2 22$'             "69 SSH_CONNECTION on web02"
cmp -s work/app-web02.log /home/ops/logs/app-web02.log && grep -q "$REMOTE_TOK" work/app-web02.log \
    && pass "70 app-web02.log copied to work/" || fail "70 scp app-web02.log from web02 to work/"
[[ $(stat -c %U /home/ops/uploads/project.tar.gz 2>/dev/null) == ops ]] && cmp -s /home/ops/uploads/project.tar.gz work/backup/project.tar.gz \
    && pass "71 project.tar.gz on web02" || fail "71 scp project.tar.gz to ~/uploads/ on web02"
diff -r project/docs /home/ops/docs &>/dev/null && [[ $(stat -c %U /home/ops/docs/index.md) == ops ]] \
    && pass "72 docs mirrored, stale.md deleted" || fail "72 rsync project/docs/ to web02 ~/docs/ with --delete"
eff=$(sshd -T 2>/dev/null)
sshd -t 2>/dev/null && pass "73 sshd configuration is correct" || fail "73 sshd configuration is correct (sshd -t)"
ok test -f /etc/ssh/sshd_config.d/90-e29.conf                           -- "73 file 90-e29.conf"
for kv in 'permitrootlogin no' 'passwordauthentication no' 'x11forwarding no'; do
    grep -qx "$kv" <<< "$eff" && pass "73 $kv" || fail "73 $kv"
done

echo "15. vim"
want=$(sed -e 's/^debug = true$/debug = false/' -e '/legacy_mode/d' -e 's#http://#https://#g' "$O/config/vim-me.conf"; echo 'max_conn = 200')
[[ "$(squeeze < config/vim-me.conf)" == "$(squeeze <<< "$want")" ]] \
    && pass "74 vim-me.conf edited" || fail "74 vim-me.conf: debug, legacy_mode, https://, max_conn"

echo "16. cron"
ct=$(crontab -u student -l 2>/dev/null | grep -v '^\s*#')
grep -qE '^30 +0?2 +\* +\* +\* +.*work/backup\.sh +.*practice/e29/project/? +>> *[^ ]*work/backup\.log +2>&1 *$' <<< "$ct" \
    && pass "75 daily 02:30 backup job" || fail "75 cron: 30 2 * * * backup.sh ... >> backup.log 2>&1"
grep -qiE '^\*/15 +0?8-17 +\* +\* +(1-5|mon-fri) +.*bin/healthcheck\.sh' <<< "$ct" \
    && pass "76 healthcheck every 15 min, Mon-Fri 08-17" || fail "76 cron: */15 8-17 * * 1-5 healthcheck.sh"

echo "17. Bash scripts and loops"
run() { out=$(cd "$P" && as_student "$@" 2>"$T/err"); rc=$?; err=$(cat "$T/err"); }
if [[ -x work/backup.sh ]]; then
    run work/backup.sh
    [[ $rc == 2 && $err == *"usage: backup.sh DIR"* ]] && pass "77 no argument: usage, exit 2" || fail "77 no argument: usage on stderr, exit 2 (exit $rc)"
    run work/backup.sh /nowhere
    [[ $rc == 1 && $err == *"no such directory: /nowhere"* ]] && pass "77 missing dir: exit 1" || fail "77 missing dir: message on stderr, exit 1 (exit $rc)"
    f=$P/work/backup/project-$(date +%F).tar.gz
    rm -f "$f"; run work/backup.sh "$P/project"
    [[ $rc == 0 && $out == *"project-$(date +%F).tar.gz" ]] && tar -tzf "$f" 2>/dev/null | grep -qE '^(\./)?project/docs/' \
        && pass "77 archive made and path printed" || fail "77 make work/backup/project-$(date +%F).tar.gz and print the path (exit $rc)"
else
    fail "77 work/backup.sh exists and is executable"
fi
want=$(cd "$O/inbox" && for f in *.txt; do echo "${f%.txt}.md"; done; echo keep.log)
[[ "$(cd inbox && ls | sort)" == "$(sort <<< "$want")" ]] && pass "78 .txt renamed to .md" || fail "78 rename the inbox/*.txt files to .md"
if [[ -x work/hostcheck.sh ]]; then
    run work/hostcheck.sh data/hosts.txt
    want=$(grep -v '^#' "$O/data/hosts.txt" | grep -v '^$' | while read -r n a; do
        case $a in web02|127.0.0.1) echo "$n up" ;; *) echo "$n down" ;; esac; done)
    [[ $rc == 0 && "$(norm <<< "$out")" == "$want" ]] && pass "79 hostcheck.sh output" || fail "79 hostcheck.sh: name up/down, one line for each host"
    grep -qE 'while +(IFS=[^ ]* +)?read' work/hostcheck.sh && pass "79 uses while read" || fail "79 uses a while read loop"
else
    fail "79 work/hostcheck.sh exists and is executable"
fi

finish
