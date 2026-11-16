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
