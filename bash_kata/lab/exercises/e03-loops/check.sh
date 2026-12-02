#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
cd "$P" || exit 1

check_script q1.sh "$(seq 1 10)"                           "1 numbers 1 to 10"
check_uses   q1.sh 'for .*\{1\.\.10\}'                     "1 uses a brace range"
check_script q2.sh $'app.log\nauth.log\nsys.log'           "2 the .log files in logs/"
check_script q3.sh $'ping web-01\nping web-02\nping db primary\nping cache-01' "3 ping each host"
check_uses   q3.sh 'while.*read'                           "3 uses while read"
check_script q4.sh "$(seq 10 -1 1; echo 'Liftoff!')"       "4 countdown and Liftoff!"
check_uses   q4.sh '\bwhile\b'                             "4 uses a while loop"
check_script q5.sh "$(for i in 1 2 3 4 5; do for j in 1 2 3 4 5; do echo "$i x $j = $((i*j))"; done; done)" \
                                                           "5 multiplication table"
check_script q6.sh $'1\n3\n5\n7\n9\n11\n13\n15'            "6 odd numbers up to 15"
check_uses   q6.sh '\bcontinue\b'                          "6 uses continue"
check_uses   q6.sh '\bbreak\b'                             "6 uses break"
check_script q7.sh "$(seq 0 2 20)"                         "7 even numbers 0 to 20"
check_uses   q7.sh 'for *\(\('                             "7 uses a C-style loop"
check_script q8.sh "$(for i in {0..9}; do echo $((1 << i)); done)" "8 doubling until > 1000"
check_uses   q8.sh '\buntil\b'                             "8 uses until"
check_script q9.sh $'1: a\n2: b c\n3: d'                   "9 numbered arguments"  a "b c" d
check_script q9.sh ''                                      "9 no arguments, no output"
check_script q10.sh $'nuts\nscrews\nwall plugs'            "10 items with count 0"

finish
