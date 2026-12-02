#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
cd "$P" || exit 1

check_script q1.sh Positive "1 positive" 5
check_script q1.sh Negative "1 negative" -3
check_script q1.sh Zero     "1 zero" 0
check_script q2.sh exists   "2 a file exists" files/readable.txt
check_script q2.sh exists   "2 a directory exists" files/dir
check_script q2.sh missing  "2 missing path" files/nope
check_script q3.sh equal     "3 equal strings with spaces" "a b" "a b"
check_script q3.sh different "3 different strings" abc abd
check_script q3.sh different "3 empty vs text" "" x
check_script q4.sh "10 is greater than 9" "4 10 > 9 (numbers, not text)" 10 9
check_script q4.sh "-2 is less than 3"    "4 -2 < 3" -2 3
check_script q4.sh "7 equals 7"           "4 7 = 7" 7 7
check_script q5.sh readable       "5 readable file" files/readable.txt
check_script q5.sh "not readable" "5 file without read permission" files/secret.txt
check_script q5.sh "not readable" "5 missing file" files/nope
check_script q5.sh "not readable" "5 a directory is not a readable file" files/dir
for a in y Y yes YES Yes; do check_script q6.sh Yes "6 '$a' is Yes" "$a"; done
for a in n N no NO; do check_script q6.sh No "6 '$a' is No" "$a"; done
check_script q6.sh "Invalid input" "6 'maybe' is invalid" maybe
check_status q6.sh 2 "6 exit status 2 when invalid" maybe
check_status q6.sh 0 "6 exit status 0 when valid" y
for n in 10 15 20; do check_script q7.sh "In range" "7 $n is in range" $n; done
for n in 9 21 -15; do check_script q7.sh "Out of range" "7 $n is out of range" $n; done
check_script q8.sh symlink      "8 symlink" files/link
check_script q8.sh directory    "8 directory" files/dir
check_script q8.sh "empty file" "8 empty file" files/empty.txt
check_script q8.sh file         "8 file" files/readable.txt
check_script q8.sh other        "8 missing / device" /dev/null
check_script q9.sh "no such directory" "9 not a directory" files/readable.txt
check_script q9.sh writable     "9 writable directory" files/dir
check_script q9.sh read-only    "9 read-only directory" files/locked
check_script q10.sh "usage: q10.sh FILE" "10 usage message" ""
check_status q10.sh 1           "10 exit 1 without a name"
check_script q10.sh script      "10 deploy.sh" deploy.sh
check_script q10.sh text        "10 app.log" app.log
check_script q10.sh text        "10 notes.txt" notes.txt
check_script q10.sh backup      "10 backup-2024-03-09.tar.gz" backup-2024-03-09.tar.gz
check_script q10.sh unknown     "10 backup-2024-3-9.tar.gz" backup-2024-3-9.tar.gz
check_script q10.sh unknown     "10 photo.jpg" photo.jpg

finish
