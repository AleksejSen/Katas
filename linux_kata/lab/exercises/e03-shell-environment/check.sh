#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

# Run in a fresh interactive shell of student, keep only the last output line
as_student_i() { su - student -c "bash -ic '$1' 2>/dev/null" 2>/dev/null | tail -n1; }

check_output q1 "$(bash -c 'compgen -b | wc -l')"                 "1 number of builtins"
if [[ -f $A/q2 ]]; then
    [[ $(sort -u "$A/q2" | norm) == "$(su - student -c 'compgen -c user' | sort -u)" ]] \
        && pass "2 commands starting with user" || fail "2 commands starting with user (sorted, no duplicates)"
else
    fail "2 commands starting with user  (missing ~/answers/e03/q2)"
fi
check_output q3 builtin                                           "3 cd is a builtin"
check_cmd    q4 '^(/usr)?/s?bin/useradd$'                         "4 path of useradd"
check_output q5 2                                                 "5 exit code of ls /nonexistent"
check_output q6 8123                                              "6 PORT from app.env"
check_cmd    q7 'alias'                                           "7 ls is an alias"
check_cmd    q12 'builtin'                                         "12 echo as a builtin"
check_cmd    q12 '/bin/echo'                                       "12 echo as a program"
check_output q13 -round                                           "13 only the exported variable reaches the child"
check_cmd    q14 'readonly variable'                              "14 readonly error message"

[[ $(as_student_i 'alias lt') == *"ls -ltr"* ]] && pass "8 alias lt in ~/.bashrc" || fail "8 alias lt='ls -ltr' in ~/.bashrc"
[[ $(as_student_i 'printenv KATA_ENV') == practice ]] && pass "9 KATA_ENV exported" || fail "9 KATA_ENV=practice exported from ~/.bashrc"
[[ $(as_student_i 'cd /tmp && hello-kata') == "hello from $P/bin" ]] \
    && pass "10 hello-kata runs from anywhere" || fail "10 hello-kata runs from anywhere (PATH, and is it executable?)"
[[ $(as_student_i 'mkcd /tmp/kata-e03/x/y && pwd') == /tmp/kata-e03/x/y ]] \
    && pass "11 mkcd function works" || fail "11 mkcd function works"
rm -rf /tmp/kata-e03

finish
