#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

# compare a comma- or newline-separated list, order-insensitive
check_list() {
    local file=$A/$1 expected=$2 label=$3
    if [[ ! -f $file ]]; then fail "$label  (missing ~/answers/e11/$1)"; return; fi
    if [[ "$(tr ', ' '\n\n' < "$file" | norm | sort)" == "$(tr ', ' '\n\n' <<< "$expected" | norm | sort)" ]]; then
        pass "$label"
    else
        fail "$label  (~/answers/e11/$1 is not right yet)"
    fi
}
pw() { getent passwd; }

check_output q1  "$(pw | cut -d: -f1 | sort)"                        "1 all usernames, sorted"
check_output q2  "$(getent group | wc -l)"                           "2 number of groups"
check_output q3  2001                                                "3 kate's UID"
check_output q4  $'e11devs\ne11ops\nkate'                            "4 kate's groups"
check_list   q5  "kate,leo"                                          "5 supplementary members of e11devs"
check_list   q6  $'kate\nmia'                                        "6 everyone in e11ops (mia is primary)"
check_output q7  "/home/leo:/bin/sh"                                 "7 leo's home:shell"
check_output q8  "$(pw | awk -F: '$3 == 0 {print $1}')"              "8 UID 0 accounts"
check_output q9  "$(pw | awk -F: '$3 >= 1000 && $3 < 65534' | wc -l)" "9 number of human accounts"
check_output q10 svc-backup                                          "10 owner of UID 990"
check_output q11 "$(pw | awk -F: '$7 ~ /(nologin|false)$/' | wc -l)" "11 accounts that cannot log in"
check_list   q12 "$(getent group sudo | cut -d: -f4)"                "12 members of sudo"
check_output q13 L                                                   "13 nina is locked"
check_output q14 "Kate Karlsson"                                     "14 kate's full name"
check_output q15 90                                                  "15 kate's maximum password age"
check_output q16 22                                                  "16 ssh port"
check_output q17 "$(id -G kate | tr ' ' '\n' | sort -n)"             "17 kate's GIDs"
check_cmd    q18 '^[[:space:]]*(\(root\)[[:space:]]+)?(NOPASSWD:[[:space:]]*)?/usr/bin/systemctl restart nginx[[:space:]]*$' "18 leo's sudo command"


# part 2: repairs
check_output q19 "$(grep -v '^#' /etc/shells)"                       "19 valid login shells"
check_list   q20 omar                                                "20 accounts whose shell is missing"
sh_of() { getent passwd "$1" | cut -d: -f7; }
ok grep -qE '^(/usr)?/bin/dash$' <<< "$(sh_of mia)"   -- "21 mia's shell is dash"
ok test "$(sh_of omar)" = /bin/bash                  -- "22 omar's shell is /bin/bash"
ok test "$(stat -c %U:%G /home/omar 2>/dev/null)" = omar:omar -- "23 /home/omar exists and omar owns it"
ok test -f /home/omar/.bashrc -a -f /home/omar/.profile -- "23 /home/omar has the /etc/skel files"
ok test "$(stat -c %U /home/omar/.bashrc 2>/dev/null)" = omar -- "23 omar owns the files in his home"
ok test "$(( 0$(stat -c %a /home/omar 2>/dev/null || echo 777) & 07 ))" = 0 -- "23 others have no access to /home/omar"
ok test "$(getent passwd omar | cut -d: -f5 | cut -d, -f1)" = "Omar Olsson" -- "24 omar's full name"

finish
