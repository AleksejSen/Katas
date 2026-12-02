#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
cd "$P" || exit 1

ok test -f workspace/notes.txt -- "1 workspace/notes.txt"
n=$(ls workspace/log[1-5].txt 2>/dev/null | wc -l)
[[ $n == 5 ]] && pass "1 workspace/log1..5.txt" || fail "1 workspace/log1..5.txt ($n of 5)"

n=$(ls photos/photo[1-3].jpg 2>/dev/null | wc -l)
[[ $n == 3 && -f inbox/photo1.jpg && ! -e photos/diagram.png ]] \
    && pass "2 jpgs copied to photos/" || fail "2 jpgs copied to photos/ (and still in inbox/)"

if [[ -f backup/old_project/README.md && -f backup/old_project/src/main.py ]]; then
    pass "3 old_project copied to backup/"
    [[ $(stat -c %Y backup/old_project/README.md) == $(stat -c %Y inbox/old_project/README.md) ]] \
        && pass "3 timestamps kept" || fail "3 timestamps kept (cp -r gives new times)"
    [[ $(stat -c %a backup/old_project/README.md) == 640 ]] \
        && pass "3 permissions kept" || fail "3 permissions kept"
else
    fail "3 old_project copied to backup/old_project"
fi

[[ -f inbox/meeting-notes.md && ! -e inbox/notes.md ]] && pass "4 notes.md renamed" || fail "4 notes.md renamed"

n=$(ls reports/report-2024-0[1-4].txt 2>/dev/null | wc -l)
[[ $n == 4 ]] && ! ls inbox/report-* &>/dev/null \
    && pass "5 reports moved" || fail "5 reports moved"

[[ ! -e inbox/tmp ]] && pass "6 inbox/tmp deleted" || fail "6 inbox/tmp deleted"
[[ ! -e inbox/-dangerous && -f inbox/keep.txt ]] && pass "7 -dangerous deleted (keep.txt kept)" \
    || fail "7 -dangerous deleted, keep.txt kept"
[[ -f inbox/my_file.txt && ! -e "inbox/my file with spaces.txt" ]] && pass "8 spaces renamed" || fail "8 spaces renamed"

if [[ -f script.sh ]]; then
    [[ $(stat -c %a script.sh) == 700 ]] && pass "9 script.sh is 700" || fail "9 script.sh is 700 (now $(stat -c %a script.sh))"
    [[ $(su student -c "$P/script.sh" 2>/dev/null) == Hello ]] && pass "9 script.sh prints Hello" || fail "9 script.sh prints Hello"
else
    fail "9 script.sh exists"
fi

[[ -f hard.txt && ! -L hard.txt && $(stat -c %i hard.txt) == $(stat -c %i original.txt) ]] \
    && pass "10 hard.txt is a hard link" || fail "10 hard.txt is a hard link"
[[ -L soft.txt && $(readlink -f soft.txt) == "$P/original.txt" ]] \
    && pass "10 soft.txt is a symlink to original.txt" || fail "10 soft.txt is a symlink to original.txt"

[[ $(cat greeting.txt 2>/dev/null) == $'Hello\nWorld\n!' ]] && pass "11 greeting.txt" || fail "11 greeting.txt (Hello / World / !)"

check_cmd q12 'character' "12 /dev/null is a character device"
check_output q13 2 "13 hard link count"

n=$(ls batch/draft[1-3].bak 2>/dev/null | wc -l)
[[ $n == 3 ]] && ! ls batch/*.txt &>/dev/null && [[ -f batch/keep.md ]] \
    && pass "14 .txt -> .bak" || fail "14 .txt -> .bak (keep.md untouched)"
[[ -f batch/summer_trip.png && -f batch/old_red_car.png ]] && ! ls batch/*\ * &>/dev/null \
    && pass "15 spaces -> underscores" || fail "15 spaces -> underscores"
n=$(ls batch/photo_000[1-3].jpg 2>/dev/null | wc -l)
[[ $n == 3 ]] && ! ls batch/IMG_* &>/dev/null \
    && pass "16 IMG_ -> photo_" || fail "16 IMG_ -> photo_"

finish
