#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
cd "$P" || exit 1

defines() { check_uses "$1" "(^|[[:space:]])(function +)?$2 *(\(\))? *\{?" "$3 defines $2"; }

defines q1.sh greet 1
check_script q1.sh $'Hello, World!\nHello, World!'          "1 greet called twice"
defines q2.sh greet_person 2
check_script q2.sh $'Hello, Ada!\nHello, Grace Hopper!'     "2 one greeting per argument" Ada "Grace Hopper"
defines q3.sh add 3
check_script q3.sh 12  "3 add 5 7" 5 7
check_script q3.sh -1  "3 add 2 -3" 2 -3
defines q4.sh is_even 4
check_script q4.sh "4 is even" "4 four" 4
check_script q4.sh "7 is odd"  "4 seven" 7
defines q5.sh counter 5
check_script q5.sh $'1\n1\n100' "5 local count"
check_uses   q5.sh '\blocal\b'  "5 uses local"
defines q6.sh greet 6
check_script q6.sh "Hello, Ada!"   "6 with a name" Ada
check_script q6.sh "Hello, Guest!" "6 without a name"
defines q7.sh factorial 7
check_script q7.sh 120     "7 factorial 5" 5
check_script q7.sh 1       "7 factorial 0" 0
check_script q7.sh 3628800 "7 factorial 10" 10
check_uses   q7.sh 'factorial[^(]*\$\(\(.*-|\$\(factorial' "7 is recursive"
defines q8.sh max 8
check_script q8.sh 42 "8 max of 3 42 7" 3 42 7
check_script q8.sh -2 "8 max of negatives" -5 -2 -9
check_script q8.sh 9  "8 max of one" 9

if [[ ! -f mathlib.sh ]]; then
    fail "9 mathlib.sh exists"
else
    check_code 'source mathlib.sh'                 ""     "9 sourcing prints nothing"
    check_code 'source mathlib.sh; square 7'       49     "9 square 7"
    check_code 'source mathlib.sh; cube 3'         27     "9 cube 3"
    check_code 'source mathlib.sh; sum 1 2 3 4'    10     "9 sum 1 2 3 4"
    check_code 'source mathlib.sh; sum'            0      "9 sum of nothing"
    check_code 'source mathlib.sh; for n in 1 2 3 4 9 13 25 97; do is_prime $n && echo $n; done' \
        $'2\n3\n13\n97'                                   "9 is_prime"
    check_code 'source mathlib.sh; is_prime 7' "" "9 is_prime prints nothing"
fi
check_script q10.sh $'3: square 9, cube 27, prime\n4: square 16, cube 64, not prime' "10 report for 3 and 4" 3 4
check_uses   q10.sh '(source|\.) .*mathlib\.sh' "10 sources mathlib.sh"

finish
