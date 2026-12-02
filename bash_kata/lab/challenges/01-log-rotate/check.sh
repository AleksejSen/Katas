#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"
cd "$P" || exit 1

# Every scenario runs on a fresh copy in t/, so the student's logs/ is untouched
T=$P/t
fresh_t() {
    rm -rf "$T"; mkdir -p "$T/archive"
    printf 'a1\n' > "$T/app.log"
    printf 'd1\n' > "$T/db.log"; chmod 640 "$T/db.log"
    : > "$T/empty.log"
    printf 'o1\n' > "$T/old app.log"
    echo x > "$T/notes.txt"
    echo n > "$T/archive/nested.log"
    chown -R student:student "$T"
}
listing() { (cd "$T" && ls -A | LC_ALL=C sort | tr '\n' '|'); }
gz() { zcat "$T/$1" 2>/dev/null; }

fresh_t
check_script rotate.sh $'rotated app.log\nrotated db.log\nskipped empty.log\nrotated old app.log' "first run: messages" t
[[ $(cat t/app.log.1 2>/dev/null) == a1 && ! -s t/app.log && -f t/app.log ]] && pass "app.log -> app.log.1, new empty app.log" || fail "app.log -> app.log.1, new empty app.log"
[[ $(stat -c %a t/db.log 2>/dev/null) == 640 ]] && pass "new db.log keeps mode 640" || fail "new db.log keeps mode 640"
[[ $(cat "t/old app.log.1" 2>/dev/null) == o1 ]] && pass "names with spaces work" || fail "names with spaces work"
[[ -f t/notes.txt && ! -e t/notes.txt.1 && ! -e t/archive/nested.log.1 ]] && pass "only *.log directly in DIR" || fail "only *.log directly in DIR"
[[ ! -e t/empty.log.1 ]] && pass "empty log not rotated" || fail "empty log not rotated"

# Run 2..5 with new content each time; default KEEP=3
for n in 2 3 4 5; do
    printf 'a%s\n' "$n" > t/app.log
    run_script rotate.sh t >/dev/null
done
[[ $(listing) == "app.log|app.log.1|app.log.2.gz|app.log.3.gz|archive|db.log|db.log.1|empty.log|notes.txt|old app.log|old app.log.1|" ]] \
    && pass "after 5 runs: only app.log, .1, .2.gz, .3.gz" || fail "after 5 runs: only app.log, .1, .2.gz, .3.gz (have: $(listing))"
[[ $(cat t/app.log.1 2>/dev/null) == a5 && $(gz app.log.2.gz) == a4 && $(gz app.log.3.gz) == a3 ]] \
    && pass "the newest content is kept, in order" || fail "the newest content is kept, in order (.1=a5, .2.gz=a4, .3.gz=a3)"

fresh_t
for n in 2 3 4 5 6 7; do printf 'a%s\n' "$n" > t/app.log; run_script rotate.sh -k 5 t >/dev/null; done
have=$(cd t && ls app.log* | LC_ALL=C sort | tr '\n' ' ')
[[ $have == "app.log app.log.1 app.log.2.gz app.log.3.gz app.log.4.gz app.log.5.gz " && $(gz app.log.5.gz) == a3 ]] \
    && pass "-k 5 keeps up to app.log.5.gz" || fail "-k 5 keeps up to app.log.5.gz (have: $have)"

rm -rf t; mkdir t; chown student:student t
check_script rotate.sh "" "no .log files: no output" t
check_status rotate.sh 0  "no .log files: exit 0" t
check_status rotate.sh 1  "missing DIR exits 1" nope
ERR=1 check_script rotate.sh "error: nope is not a directory" "missing DIR message" nope
check_status rotate.sh 2  "no arguments exits 2"
check_status rotate.sh 2  "-k 1 is rejected" -k 1 t
check_status rotate.sh 2  "-k abc is rejected" -k abc t
out=$(ERR=1 run_script rotate.sh); [[ $out == usage:* ]] && pass "usage message" || fail "usage message (starts with usage:)"
rm -rf "$T"

finish
