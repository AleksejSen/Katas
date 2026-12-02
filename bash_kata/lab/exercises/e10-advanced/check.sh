#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
cd "$P" || exit 1

check_script q1.sh "hello, nobody" "1 works without an argument (set -u)"
check_script q1.sh "hello, Ada"    "1 with an argument" Ada
check_status q1.sh 1               "1 stops with status 1 at the failure"
check_uses   q1.sh 'set +-(euo pipefail|e +-u +-o +pipefail)' "1 uses set -euo pipefail"

check_script q2.sh "verbose=1 count=3 words=a b" "2 -v -n 3 a b" -v -n 3 a b
check_script q2.sh "verbose=0 count=1 words=x"   "2 defaults" x
check_script q2.sh "verbose=1 count=7 words=a"   "2 bundled -vn7" -vn7 a
check_script q2.sh "usage: q2.sh [-v] [-n NUM] WORD..." "2 -h prints usage" -h
check_status q2.sh 0 "2 -h exits 0" -h
check_script q2.sh "" "2 unknown option: nothing on stdout" -x
check_status q2.sh 2 "2 unknown option exits 2" -x
check_uses   q2.sh '\bgetopts\b' "2 uses getopts"

check_script q3.sh "file=a.txt verbose=1 rest=-x y" "3 long options and --" --verbose --file a.txt -- -x y
check_script q3.sh "file=b verbose=1 rest=z"        "3 short options" -f b -v z
check_script q3.sh "file= verbose=0 rest="          "3 no options"
check_status q3.sh 2 "3 --file without a value exits 2" --file
ERR=1 check_script q3.sh "error: --file needs a value" "3 error message" --file

check_script q4.sh $'a@b.se: email\n+46701234567: phone\nhttps://x.io: url\nhttp://: invalid\na@b: invalid\n12345: invalid\nab cd@x.y: invalid\n0123456: phone' \
    "4 classify" a@b.se +46701234567 https://x.io http:// a@b 12345 "ab cd@x.y" 0123456

check_script q5.sh $'11111111\n10\n255\nff' "5 base conversion"

check_script q6.sh March    "6 3" 3
check_script q6.sh March    "6 03" 03
check_script q6.sh August   "6 08 (not octal!)" 08
check_script q6.sh December "6 12" 12
for bad in 13 0 abc ""; do
    check_script q6.sh "invalid month" "6 '$bad' is invalid" "$bad"
done
check_status q6.sh 1 "6 exits 1 when invalid" 13
check_uses   q6.sh 'declare +-A' "6 uses an associative array"

check_script q7.sh $'OK: hi\nFAIL(2): ls: cannot access \'/nonexistent\': No such file or directory\nOK:\ndone' "7 run with captured output"

check_script q8.sh $'inside: 2\noutside: 1\n'"$P" "8 subshell scope"

rm -f /tmp/pwned
check_script q9.sh $'greeting=hello world\nhost=db.internal\nname=$(touch /tmp/pwned)\npath=/srv/app\nport=8080' "9 parsed config, sorted"
[[ ! -e /tmp/pwned ]] && pass "9 nothing from the config was executed" || fail "9 nothing from the config was executed (/tmp/pwned exists)"
check_avoids q9.sh '(^|[;&|[:space:]])(source|eval|\.)[[:space:]]' "9 no source / eval"
rm -f /tmp/pwned

check_uses   q10.sh '^usage\(\)|^function usage' "10 has usage()"
check_uses   q10.sh '^main\(\)|^function main'   "10 has main()"
[[ $(grep -v '^[[:space:]]*$' q10.sh 2>/dev/null | tail -n1) == 'main "$@"' ]] && pass '10 last line is main "$@"' || fail '10 last line is main "$@"'
check_uses   q10.sh 'set +-euo pipefail' "10 strict mode"
out=$(run_script q10.sh -h); [[ $out == usage:* ]] && pass "10 -h prints usage" || fail "10 -h prints usage"
check_status q10.sh 0 "10 -h exits 0" -h
check_script q10.sh "" "10 no arguments: nothing on stdout"
check_status q10.sh 1 "10 no arguments exits 1"
check_script q10.sh $'three.txt: 3 lines\ntwo.txt: 2 lines' "10 counts lines" three.txt two.txt
ERR=1 check_script q10.sh "error: nope.txt not found" "10 missing file message" nope.txt
check_status q10.sh 1 "10 missing file exits 1" nope.txt

finish
