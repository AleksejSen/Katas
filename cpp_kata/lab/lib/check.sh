#!/usr/bin/env bash
# Helpers for exercise check.sh scripts. Sourced by check.sh.
# The kata runner sets: LAB (lab directory), W (your work directory).

EX_DIR=$(cd "$(dirname "$0")" && pwd)       # the exercise directory
EX_NAME=$(basename "$EX_DIR")               # e.g. e02-strings
EX=${EX_NAME%%-*}                           # e.g. e02
B=$W/.build                                 # build output
mkdir -p "$B"

FAILED=0
pass() { echo -e "  \e[32m✔\e[0m $*"; }
fail() { echo -e "  \e[31m✘\e[0m $*"; FAILED=1; }
note() { echo -e "      \e[2m$*\e[0m"; }
section() { echo -e "\n  \e[1m$*\e[0m"; }
finish() { exit "$FAILED"; }

source "$LAB/lib/flags.sh"

# Show the first lines of a compiler log, without the long "In file" noise
show_errors() {
    grep -E ': (fatal )?(error|warning):|multiple definition|undefined reference' "$1" \
        | grep -v 'cc1plus: all warnings' | head -n "${2:-12}" \
        | sed "s|$W/||g; s|$EX_DIR/||g; s|^|      |"
}

# Indent program output and make paths short
indent() { sed "s|$W/||g; s/^==[0-9]*==//; s/^/      /"; }

# build <output> <sources...>: compile with warnings as errors and sanitizers.
# Returns the compiler status. The log is in $B/<output>.log
build() {
    local out=$1; shift
    "$CXX" "${STD_FLAGS[@]}" "${SAN_FLAGS[@]}" "$@" -o "$B/$out" >"$B/$out.log" 2>&1
}

# Test names in a test file, in file order
test_names() { grep -oP '^\s*TEST\("\K[^"]+' "$1"; }

# run_tests [extra sources...]: build tests/test.cpp with your task.cpp
# (when it exists) and run each TEST in its own process.
run_tests() {
    local t=$EX_DIR/tests/test.cpp srcs=() name out
    [[ -f $W/task.cpp ]] && srcs+=("$W/task.cpp")
    srcs+=("$@")
    if ! build tests "$t" "${srcs[@]}"; then
        fail "the tests do not compile with your code. First errors:"
        show_errors "$B/tests.log" 15
        note "full log: $B/tests.log"
        while read -r name; do fail "$name  (not built)"; done < <(test_names "$t")
        return 1
    fi
    while read -r name; do
        out=$(cd "$W" && timeout 10 "$B/tests" --run "$name" 2>&1)
        case $? in
            0)   pass "$name" ;;
            124) fail "$name  (timeout: more than 10 s)" ;;
            *)   fail "$name"
                 if grep -q '^FAIL' <<<"$out"; then
                     sed -n '/^FAIL/,$p' <<<"$out" | tail -n +2 | head -n 4 | sed "s|$W/||g; s|$EX_DIR/||g"
                 else
                     grep -m1 -E 'ERROR: AddressSanitizer|runtime error|SUMMARY|LeakSanitizer|terminate' <<<"$out" \
                         | indent
                 fi ;;
        esac
    done < <(test_names "$t")
}

# compile_fail <file in tests/fail> <label>: the file must NOT compile
compile_fail() {
    local f=$EX_DIR/tests/fail/$1
    if "$CXX" "${STD_FLAGS[@]}" -fsyntax-only "$f" >"$B/fail.log" 2>&1; then
        fail "$2  (it compiles, but it must not)"
    else
        pass "$2"
    fi
}

# Text of one task region in a file: from the line "// [task N]" to the next
# "// [task" marker. Comments and string literals are removed.
region_raw() {
    awk -v n="$2" '
        /\/\/ \[task [0-9]+\]/ { inside = ($0 ~ "\\[task " n "\\]") ; next }
        inside' "$1"
}
region() { region_raw "$@" | sed -E 's://.*$::; s/"([^"\\]|\\.)*"/""/g'; }

# True if the task region still has the TODO of the starter code
todo() { region_raw "$W/$1" "$2" | grep -q 'TODO'; }

# forbid <file> <task> <regex> <label>: the task region must not match regex
forbid() {
    if todo "$1" "$2"; then fail "$4  (not done yet)"; return; fi
    if region "$W/$1" "$2" | grep -qE -- "$3"; then fail "$4"; else pass "$4"; fi
}

# require <file> <task> <regex> <label>: the task region must match regex
require() {
    if todo "$1" "$2"; then fail "$4  (not done yet)"; return; fi
    if region "$W/$1" "$2" | grep -qE -- "$3"; then pass "$4"; else fail "$4"; fi
}

# answer <qN> <expected> <label>: compare the file answers/qN (trimmed)
answer() {
    local f=$W/answers/$1
    if [[ ! -s $f ]]; then
        fail "$3  (missing answers/$1)"
    elif [[ "$(sed -e 's/^[[:space:]]*//; s/[[:space:]]*$//; /^$/d' "$f")" == "$2" ]]; then
        pass "$3"
    else
        fail "$3  (answers/$1 is not right yet)"
    fi
}

# answer_re <qN> <extended regex> <label>
answer_re() {
    local f=$W/answers/$1
    if [[ ! -s $f ]]; then fail "$3  (missing answers/$1)"
    elif grep -qE -- "$2" "$f"; then pass "$3"
    else fail "$3  (answers/$1 does not look right yet)"
    fi
}
