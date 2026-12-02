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

finish
