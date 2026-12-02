#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
cd "$P" || exit 1

check_script q1.sh $'10\n30\n50\n10 20 30 40 50'          "1 first, third, last, all"
check_uses   q1.sh '\[-1\]|: *-1'                          "1 negative index for the last"
check_script q2.sh $'2\n[a]\n[b c]'                        "2 count and elements" a "b c"
check_script q2.sh '0'                                     "2 no arguments"
check_script q3.sh "3 colors: red green blue"              "3 appended colors"
check_uses   q3.sh '\+= *\('                               "3 uses +=( )"
check_script q4.sh $'1 2 4 5\n0 1 3 4'                     "4 element removed, indexes kept"
check_uses   q4.sh '\bunset\b'                             "4 uses unset"
check_script q5.sh "3 4 5 6"                               "5 slice"
check_uses   q5.sh '\[@\]:[0-9]+:[0-9]+'                   "5 uses \${arr[@]:offset:length}"
check_script q6.sh "4 hosts"$'\n'"$(tail -n1 hosts.txt)"   "6 lines read with mapfile"
check_uses   q6.sh '\b(mapfile|readarray)\b'               "6 uses mapfile"
check_script q7.sh alice   "7 nginx -> alice" nginx
check_script q7.sh dave    "7 log shipper -> dave" "log shipper"
check_script q7.sh unknown "7 unknown service" mysql
check_uses   q7.sh 'declare +-A|local +-A'                 "7 uses declare -A"
check_script q8.sh Found       "8 alice" alice
check_script q8.sh Found       "8 'carol ann'" "carol ann"
check_script q8.sh "Not found" "8 carol (not exact)" carol
check_script q8.sh "Not found" "8 eve" eve
check_script q9.sh $'1\n2\n5\n9\n18' "9 sorted numerically" 5 2 18 1 9
check_script q10.sh $'4\nx\ny\nz z\nw' "10 merged array"

finish
