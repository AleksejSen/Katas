#!/usr/bin/env bash
# Helpers for exercise setup.sh / check.sh scripts. Sourced, runs as root.
# Builds on the challenge helpers (pass, fail, check_answer, finish, ...).
source "$(dirname "${BASH_SOURCE[0]}")/../challenges/lib.sh"

# Name of the current exercise (e.g. e05-undo) and its short id (e05)
EX_NAME=$(basename "$(cd "$(dirname "$0")" && pwd)")
EX=${EX_NAME%%-*}
P=/home/student/practice/$EX      # practice repos for this exercise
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
# output of git commands can be saved as is.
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

# check_sorted <answer-file> <expected-text> <label>
# Like check_output, but line order does not matter.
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

# check_cmd <answer-file> <regex> <label>
# For "write the command" questions: the file must contain a command
# matching the extended regex (e.g. 'git +restore +--staged').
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

# check_word <answer-file> <regex> <label>: a one-word answer, any case
check_word() {
    local file=$A/$1 re=$2 label=$3
    if [[ ! -f $file ]]; then
        fail "$label  (missing ~/answers/$EX/$1)"
    elif norm < "$file" | grep -qiE -- "^($re)$"; then
        pass "$label"
    else
        fail "$label  (~/answers/$EX/$1 is not right yet)"
    fi
}

# ok <test-command...> -- <label>: pass if the test command succeeds
ok() {
    local args=() label
    while [[ $1 != -- ]]; do args+=("$1"); shift; done
    shift; label=$*
    if "${args[@]}" &>/dev/null; then pass "$label"; else fail "$label"; fi
}

# --- building repos in setup.sh ---------------------------------------------
# Setup runs as root. Every commit gets a fixed author and a date from a
# clock that ticks one hour per commit, so the same setup always builds the
# same commit hashes.

export GIT_CONFIG_GLOBAL=/dev/null     # root's own settings never leak in
export GIT_AUTHOR_NAME="Ada Lovelace" GIT_AUTHOR_EMAIL="ada@example.com"
export GIT_COMMITTER_NAME="Ada Lovelace" GIT_COMMITTER_EMAIL="ada@example.com"
CLOCK=1709283600                       # 2024-03-01 09:00 UTC

# tick: advance the clock one hour (call before merge, tag -a, ...)
tick() {
    CLOCK=$((CLOCK + 3600))
    export GIT_AUTHOR_DATE="@$CLOCK +0000" GIT_COMMITTER_DATE="@$CLOCK +0000"
}

# author "Name" "email": who the next commits are by (author and committer)
author() {
    export GIT_AUTHOR_NAME=$1 GIT_AUTHOR_EMAIL=$2 GIT_COMMITTER_NAME=$1 GIT_COMMITTER_EMAIL=$2
}

# new_repo <dir>: create an empty repo on branch main and cd into it
new_repo() {
    mkdir -p "$1" && cd "$1" && git init -q -b main
}

# put <file> <line...>: write the lines to the file (creating directories)
put() {
    local f=$1; shift
    mkdir -p "$(dirname "$f")"
    printf '%s\n' "$@" > "$f"
}

# commit <message> [git commit options...]: commit everything staged
commit() {
    local msg=$1; shift
    tick
    git commit -q --no-verify -m "$msg" "$@"
}

# save <message> <files...>: add the files and commit them
save() {
    local msg=$1; shift
    git add -- "$@" && commit "$msg"
}

# ensure_identity: the student needs user.name/email to commit. If e00 was
# skipped, set a placeholder so the exercise still works.
ensure_identity() {
    if ! sgit config --global user.name >/dev/null; then
        sgit config --global user.name "Kata Student"
        sgit config --global user.email "student@git-lab"
        echo "NOTE: no git identity was set; using 'Kata Student'. Do e0 to set your own."
    fi
}

# --- checking repos in check.sh ---------------------------------------------

# sgit <git args...>: run git as student, with student's settings. Use it
# for every check, so the checker never leaves root-owned files in a repo.
sgit() {
    setpriv --reuid=student --regid=student --init-groups \
        env -i HOME=/home/student USER=student PATH=/usr/local/bin:/usr/bin:/bin \
        LANG=C.UTF-8 GIT_OPTIONAL_LOCKS=0 GIT_PAGER=cat git "$@" 2>/dev/null
}

# check_git <repo> <expected> <label> <git args...>
# The output of `git -C repo ARGS` must equal EXPECTED (spacing ignored).
check_git() {
    local repo=$1 expected=$2 label=$3 out; shift 3
    out=$(sgit -C "$repo" "$@")
    if [[ "$(squeeze <<< "$out")" == "$(printf '%s\n' "$expected" | squeeze)" ]]; then
        pass "$label"
    else
        fail "$label"
    fi
}

# check_hash <answer-file> <full-hash> <label>: the answer is the commit
# hash, full or abbreviated (at least 7 characters)
check_hash() {
    local file=$A/$1 full=$2 label=$3 got
    if [[ ! -f $file ]]; then
        fail "$label  (missing ~/answers/$EX/$1)"
        return
    fi
    got=$(norm < "$file" | head -n1 | tr 'A-F' 'a-f')
    if [[ ${#got} -ge 7 && $got =~ ^[0-9a-f]+$ && $full == "$got"* ]]; then
        pass "$label"
    else
        fail "$label  (~/answers/$EX/$1 is not right yet)"
    fi
}

# msgs <repo> [rev]: commit subjects, oldest first
msgs() { sgit -C "$1" log --reverse --format=%s "${2:-HEAD}"; }

# files_in <repo> <rev>: the files a commit changed (A/M/D/R + name)
files_in() { sgit -C "$1" show --format= --name-status "$2"; }

# clean_tree <repo>: no staged or unstaged changes to tracked files
clean_tree() { [[ -z $(sgit -C "$1" status --porcelain --untracked-files=no) ]]; }
