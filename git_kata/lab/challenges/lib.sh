#!/usr/bin/env bash
# Shared helpers for setup.sh / check.sh scripts. Sourced, runs as root.
# $STATE is set by the kata runner: a root-only directory for this challenge.

ANS=/home/student/answers
FAILED=0

pass() { echo -e "  \e[32m✔\e[0m $*"; }
fail() { echo -e "  \e[31m✘\e[0m $*"; FAILED=1; }

# Trim whitespace and drop empty lines so formatting doesn't matter
norm() { sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' -e '/^$/d'; }

# check_answer <answer-file-name> <expected-text> <description>
check_answer() {
    local file=$ANS/$1 expected=$2 label=$3
    if [[ ! -f $file ]]; then
        fail "$label  (missing ~/answers/$1)"
        return
    fi
    if [[ "$(norm < "$file")" == "$(printf '%s\n' "$expected" | norm)" ]]; then
        pass "$label"
    else
        fail "$label  (~/answers/$1 is not right yet)"
    fi
}

# Run a command as another user, detached from the terminal (it survives the
# kata command exiting): spawn <user> <command...>   -> prints the PID
spawn() {
    local user=$1; shift
    setsid setpriv --reuid="$user" --regid="$(id -g "$user")" --init-groups \
        "$@" </dev/null >/dev/null 2>&1 &
    echo $!
}

# Kill processes left over from a previous run: killall_path <path-prefix>
killall_path() { pkill -9 -f "$1" 2>/dev/null || true; }

ensure_user() {
    id "$1" &>/dev/null || useradd -m -s /bin/bash "$1"
}

answers_dir() {
    mkdir -p "$ANS"
    chown student:student "$ANS"
}

finish() { exit "$FAILED"; }
