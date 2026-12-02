#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"
cd "$P" || exit 1

D=$P/backups
reset_dest() { rm -rf "$D"; }
run_with_env() {
    local stamp=$1; shift
    (cd "$P" && timeout 20 setpriv --reuid=student --regid=student --init-groups \
        env -i HOME=/home/student PATH=/usr/bin:/bin BACKUP_STAMP="$stamp" bash backup.sh "$@" </dev/null 2>/dev/null)
}
names() { (cd "$D" 2>/dev/null && ls | tr '\n' ' '); }

reset_dest
out=$(run_with_env 20240101-010000 site backups)
[[ $(norm <<< "$out") == "backups/site-20240101-010000.tar.gz"$'\n'"kept 1, removed 0" ]] \
    && pass "first run: prints the archive and kept/removed" || fail "first run: prints the archive and kept/removed"
A=$D/site-20240101-010000.tar.gz
if [[ -f $A ]]; then
    pass "DEST created, archive named NAME-STAMP.tar.gz"
    list=$(tar -tzf "$A" | grep -v '/$' | LC_ALL=C sort | tr '\n' '|')
    [[ $list == "site/css/main.css|site/docs/user guide.txt|site/index.html|site/uploads/photo.jpg|" ]] \
        && pass "archive content: site/..., no *.tmp, no cache dirs" || fail "archive content: site/..., no *.tmp, no cache dirs (got: $list)"
else
    fail "DEST created, archive named NAME-STAMP.tar.gz"
fi

touch "$D/other-20200101-000000.tar.gz"; chown student:student "$D/other-20200101-000000.tar.gz"
for d in 02 03 04 05 06 07; do run_with_env 202401$d-010000 site backups >/dev/null; done
[[ $(names) == "other-20200101-000000.tar.gz site-20240103-010000.tar.gz site-20240104-010000.tar.gz site-20240105-010000.tar.gz site-20240106-010000.tar.gz site-20240107-010000.tar.gz " ]] \
    && pass "keeps the 5 newest, leaves other names alone" || fail "keeps the 5 newest, leaves other names alone (have: $(names))"
out=$(run_with_env 20240108-010000 -n 2 site backups)
[[ $(norm <<< "$out" | tail -n1) == "kept 2, removed 4" ]] && pass "-n 2: kept 2, removed 4" || fail "-n 2: kept 2, removed 4"
[[ $(names) == "other-20200101-000000.tar.gz site-20240107-010000.tar.gz site-20240108-010000.tar.gz " ]] \
    && pass "-n 2 leaves two archives" || fail "-n 2 leaves two archives (have: $(names))"

[[ ! -e $D/.backup.lock ]] && pass "lock removed after a run" || fail "lock removed after a run"
mkdir "$D/.backup.lock"
out=$(cd "$P" && setpriv --reuid=student --regid=student --init-groups env -i PATH=/usr/bin:/bin BACKUP_STAMP=20240109-010000 bash backup.sh site backups 2>&1 </dev/null); st=$?
[[ $st == 1 && $(norm <<< "$out") == "error: another backup is running" ]] && pass "refuses to run while locked" || fail "refuses to run while locked (exit 1 + message)"
[[ ! -e $D/site-20240109-010000.tar.gz ]] && pass "no archive made while locked" || fail "no archive made while locked"
[[ -d $D/.backup.lock ]] && pass "someone else's lock is left alone" || fail "someone else's lock is left alone"
rmdir "$D/.backup.lock"

check_status backup.sh 1 "missing SRC exits 1" nope backups
ERR=1 check_script backup.sh "error: nope is not a directory" "missing SRC message" nope backups
[[ ! -e $D/.backup.lock ]] && pass "lock removed after an error" || fail "lock removed after an error"
check_status backup.sh 2 "one argument exits 2" site
check_status backup.sh 2 "-n 0 is rejected" -n 0 site backups
out=$(ERR=1 run_script backup.sh); [[ $out == usage:* ]] && pass "usage message" || fail "usage message (starts with usage:)"
reset_dest

finish
