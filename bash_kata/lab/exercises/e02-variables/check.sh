#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
cd "$P" || exit 1

check_script q1.sh "My name is Ada and I am 36 years old"      "1 name and age"
check_script q2.sh $'home=/home/student\nchild sees custom_value' "2 HOME and an exported variable"
check_script q3.sh $'26\nHello World, Shell is Great\nHELLO WORLD, BASH IS GREAT\nWorld' \
                                                               "3 length, replace, upper, substring" "Hello World, Bash is Great"
check_script q3.sh $'14\nab cdefShell Ba\nAB CDEFBASH BA\nfBash' "3 works on another string" "ab cdefBash Ba"
check_uses   q3.sh '\$\{#'                                     "3 uses \${#var}"
check_avoids q3.sh '\b(sed|tr|cut|awk)\b'                 "3 no sed/tr/cut/awk"
check_script q4.sh $'access.log.gz\n/var/log/nginx\naccess.log\ngz' "4 parts of a path" /var/log/nginx/access.log.gz
check_script q4.sh $'b.tar.xz\n/a\nb.tar\nxz'                  "4 another path" /a/b.tar.xz
check_avoids q4.sh '\b(basename|dirname|sed|cut|awk)\b'   "4 parameter expansion only"
check_script q5.sh "found 4 config files"                      "5 count .conf files"
check_script q6.sh $'22\n12\n85\n3\n2'                         "6 arithmetic on 17 and 5" 17 5
check_script q6.sh $'10\n-6\n16\n0\n2'                         "6 arithmetic on 2 and 8" 2 8
check_script q7.sh "Hello, Linus!"                             "7 with a name" Linus
check_script q7.sh "Hello, Guest!"                             "7 without a name"
check_script q7.sh "Hello, Guest!"                             "7 with an empty name" ""
check_script q8.sh $'Hello\nHello'                             "8 default assigned"
out=$(cd "$P" && setpriv --reuid=student --regid=student --init-groups env -i GREETING=Hej PATH=/usr/bin:/bin bash q8.sh </dev/null 2>/dev/null | norm)
[[ $out == $'Hej\nHej' ]] && pass "8 uses GREETING when set" || fail "8 uses GREETING when set"
check_script q9.sh ok                                          "9 prints ok with an argument" x
check_status q9.sh 1                                           "9 fails without an argument"
check_uses   q9.sh '\$\{1:\?'                                  "9 uses \${1:?...}"
rm -rf /tmp/kata-e02
check_script q10.sh "my report.txt"                            "10 one file with a space in its name"
rm -rf /tmp/kata-e02

finish
