#!/usr/bin/env bash
# Helpers for exercise setup.sh / check.sh scripts. Sourced, runs as root.
# Builds on the challenge helpers (pass, fail, check_answer, finish, ...).
source "$(dirname "${BASH_SOURCE[0]}")/../challenges/lib.sh"

# Name of the current exercise (e.g. e05-cut-sort-uniq) and its short id (e05)
EX_NAME=$(basename "$(cd "$(dirname "$0")" && pwd)")
EX=${EX_NAME%%-*}
P=/home/student/practice/$EX      # practice files for this exercise
A=$ANS/$EX                        # answer files for this exercise

# Fresh practice + answers directories (run from setup.sh)
fresh_dirs() {
    rm -rf "$P" "$A"
    mkdir -p "$P" "$A"
}

# Hand everything under practice/ and answers/ to student (end of setup.sh)
give_to_student() {
    chown -R student:student /home/student/practice "$ANS"
}

# Squeeze runs of blanks and trim each line: "  3 foo" == "3   foo"
squeeze() { tr -s ' \t' ' ' | norm; }

# check_output <answer-file> <expected-text> <label>
# Like check_answer, but spacing inside a line does not matter, so the
# output of uniq -c, wc, column and friends can be saved as is.
check_output() {
    local file=$A/$1 expected=$2 label=$3
    if [[ ! -f $file ]]; then
        fail "$label  (missing ~/answers/$EX/$1)"
    elif [[ "$(squeeze < "$file")" == "$(printf '%s\n' "$expected" | squeeze)" ]]; then
        pass "$label"
    else
        fail "$label  (~/answers/$EX/$1 is not right yet)"
    fi
}

# check_cmd <answer-file> <regex> <label>
# For "write the command" questions: the file must contain a command
# matching the extended regex (e.g. 'tail +-f').
check_cmd() {
    local file=$A/$1 re=$2 label=$3
    if [[ ! -f $file ]]; then
        fail "$label  (missing ~/answers/$EX/$1)"
    elif grep -qE -- "$re" "$file"; then
        pass "$label"
    else
        fail "$label  (~/answers/$EX/$1 does not look right yet)"
    fi
}

# ok <test-command...> -- <label>: pass if the test command succeeds
ok() {
    local args=() label
    while [[ $1 != -- ]]; do args+=("$1"); shift; done
    shift; label=$*
    if "${args[@]}" &>/dev/null; then pass "$label"; else fail "$label"; fi
}

# check_sorted <answer-file> <expected-text> <label>
# Like check_output, but line order does not matter (e.g. grep -r output).
check_sorted() {
    local file=$A/$1 expected=$2 label=$3
    if [[ ! -f $file ]]; then
        fail "$label  (missing ~/answers/$EX/$1)"
    elif [[ "$(squeeze < "$file" | sort)" == "$(printf '%s\n' "$expected" | squeeze | sort)" ]]; then
        pass "$label"
    else
        fail "$label  (~/answers/$EX/$1 is not right yet)"
    fi
}

# --- script exercises -------------------------------------------------------
# The student writes scripts in ~/practice/eNN/. The checker runs them as
# student, from $P, with a time limit, and compares what they print.

# run_script <script> [args...]: run ~/practice/eNN/<script> as student.
# stdin comes from $IN when set, else /dev/null. Prints stdout (and stderr
# when ERR=1); returns the script's exit status.
run_script() {
    local script=$1; shift
    local redir=/dev/null
    [[ ${ERR:-0} == 1 ]] && redir=/dev/stdout
    (cd "$P" && timeout 10 setpriv --reuid=student --regid=student --init-groups \
        env -i HOME=/home/student USER=student PATH=/usr/local/bin:/usr/bin:/bin LANG=C.UTF-8 \
        bash "$P/$script" "$@" < <(printf '%s' "${IN:-}") 2>"$redir")
}

# check_script <script> <expected-output> <label> [args...]
# Leading/trailing spaces and blank lines do not matter.
check_script() {
    local script=$1 expected=$2 label=$3 out; shift 3
    if [[ ! -f $P/$script ]]; then
        fail "$label  (missing ~/practice/$EX/$script)"
        return
    fi
    out=$(run_script "$script" "$@")
    if [[ "$(norm <<< "$out")" == "$(printf '%s\n' "$expected" | norm)" ]]; then
        pass "$label"
    else
        fail "$label  ($script${*:+ $*} printed something else)"
    fi
}

# check_status <script> <expected-exit-status> <label> [args...]
check_status() {
    local script=$1 want=$2 label=$3 got; shift 3
    if [[ ! -f $P/$script ]]; then
        fail "$label  (missing ~/practice/$EX/$script)"
        return
    fi
    run_script "$script" "$@" >/dev/null; got=$?
    if [[ $got == "$want" ]]; then pass "$label"; else fail "$label  (exit status $got, want $want)"; fi
}

# check_code <bash-code> <expected-output> <label>: run a line of bash as
# student in $P, e.g. check_code 'source mathlib.sh; square 4' 16 "square 4"
check_code() {
    local code=$1 expected=$2 label=$3 out
    out=$(cd "$P" && timeout 10 setpriv --reuid=student --regid=student --init-groups \
        env -i HOME=/home/student USER=student PATH=/usr/local/bin:/usr/bin:/bin LANG=C.UTF-8 \
        bash -c "$code" < <(printf '%s' "${IN:-}") 2>/dev/null)
    if [[ "$(norm <<< "$out")" == "$(printf '%s\n' "$expected" | norm)" ]]; then
        pass "$label"
    else
        fail "$label  ($code printed something else)"
    fi
}

# code_of <script>: the script without comments
code_of() { sed -E 's/(^|[[:space:]])#.*//' "$P/$1" 2>/dev/null; }

# check_uses <script> <regex> <label>: the script must use a construct
# (comments are ignored), e.g. check_uses q3.sh '\bwhile\b' "uses a while loop"
check_uses() {
    if [[ -f $P/$1 ]] && code_of "$1" | grep -qE -- "$2"; then pass "$3"; else fail "$3"; fi
}

# check_avoids <script> <regex> <label>: the script must NOT use something
check_avoids() {
    if [[ -f $P/$1 ]] && ! code_of "$1" | grep -qE -- "$2"; then pass "$3"; else fail "$3"; fi
}

# starter <script> <comment...>: an empty script for the student to fill in
starter() {
    local script=$1; shift
    printf '#!/usr/bin/env bash\n# %s\n\n' "$*" > "$P/$script"
    chmod 755 "$P/$script"
}
