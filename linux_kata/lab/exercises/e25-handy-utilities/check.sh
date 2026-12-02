#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
cd "$P" || exit 1

check_output q1 access.log.2                                     "1 basename without .gz"
check_output q2 /var/log/nginx                                   "2 dirname"
check_output q3 /home/student/practice/e25/releases/v1.4.2       "3 realpath of links/current"
check_cmd    q4 'mktemp +(-d|--directory)'                        "4 safe temporary directory"
[[ -f app.conf.orig ]] && diff -q app.conf <(patch -s -o - app.conf.orig fix.patch 2>/dev/null) &>/dev/null \
    && pass "5 fix.patch applied to app.conf" || fail "5 fix.patch applied to app.conf"
check_output q6 "$(diff -u app.conf.orig app.conf | grep -c '^[-+][^-+]')" "6 number of changed lines in the diff"
check_output q7 1501                                             "7 first differing byte"
check_output q8 $'bob\nerin'                                     "8 users who left"
[[ $(ls part_* 2>/dev/null | tr '\n' ' ') == "part_aa part_ab part_ac " ]] && cat part_* 2>/dev/null | cmp -s - big.log \
    && pass "9 big.log split into part_aa..part_ac" || fail "9 big.log split into 1000-line parts part_aa, part_ab, part_ac"
check_output q10 SN=KATA-7731-XQ                                  "10 serial number at offset 512"
check_output q11 'the vault code is 4-8-15-16'                    "11 decoded secret"
check_output q12 1f8b0800                                         "12 first 4 bytes of mystery.bin"
check_output q13 $'512\n1.5K\n1.0M\n5.0G'                         "13 human-readable sizes"
[[ $(cat cities-utf8.txt 2>/dev/null) == "Göteborg, Malmö, Västerås" ]] && pass "14 cities-utf8.txt" || fail "14 cities-utf8.txt is the UTF-8 version"
[[ $(cat nginx.conf 2>/dev/null) == "$(printf 'server {\n    listen 8080;\n    server_name app01.example.com;\n    root /srv/$app;\n}')" ]] \
    && pass "15 nginx.conf rendered (and \$app left alone)" || fail "15 nginx.conf rendered (only APP_PORT and APP_HOST replaced)"
check_output q16 124                                              "16 exit status of timeout"
check_sorted q17 $'IMG_0001.jpg\nIMG_0001_backup.jpg\nIMG_0003.jpg\ncopy_of_IMG_0001.jpg\nholiday.jpg' "17 files that have a duplicate"
check_cmd    q18 '^\S+ +\S+ +\S+ +\S+ +\S+ +flock +.*backup\.sh'                     "18 cron line with flock"
check_sorted q19 "$(diff -rq site-old site-new)"                   "19 summary of differing files"
check_output q20 $'2147483648\n536870912\n10240\n1'                "20 sizes in bytes"

finish
