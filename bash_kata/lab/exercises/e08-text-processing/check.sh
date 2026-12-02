#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
cd "$P" || exit 1

check_script q1.sh "$(grep -w ERROR app.log | grep -v ERRORS; echo 'total: 4')" "1 ERROR lines and total"
check_script q2.sh 3 "2 warn in any case"
check_script q3.sh $'host = db.internal\nport = 5432\ncache_host = db.internal\ntimeout = 30' "3 replaced, no comments or blanks"
check_uses   q3.sh '\bsed\b' "3 uses sed"
check_script q4.sh "$(sed 3d app.conf)" "4 without line 3"
check_script q5.sh $'Alice\nBob\nCarol\nDave\nEve\nFrank\nGrace' "5 names"
check_script q6.sh $'Alice Berlin\nCarol Berlin\nDave Madrid\nFrank Oslo' "6 older than 30"
check_uses   q6.sh '\bawk\b' "6 uses awk"
check_script q7.sh $'35300\n5042.86' "7 sum and average"
check_script q8.sh $'Berlin 2\nMadrid 2\nParis 2\nOslo 1' "8 people per city"
check_script q9.sh $'41 10.0.0.5\n27 192.168.1.20\n19 10.0.0.9' "9 top 3 IPs"
IN=$'The cat. the DOG; a cat!\nDog? the end' check_script q10.sh $'the 3\ncat 2\ndog 2\na 1\nend 1' "10 word frequencies"
check_uses   q10.sh '\btr\b' "10 uses tr"
check_script q11.sh $'12:01:10\n12:01:12\n12:05:00' "11 unique ERROR times"
check_script q12.sh $'200: 70\n301: 9\n404: 15\n500: 6' "12 requests per status"

finish
