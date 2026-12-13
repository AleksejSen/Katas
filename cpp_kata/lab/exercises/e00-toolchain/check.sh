#!/usr/bin/env bash
source "$LAB/lib/check.sh"

# prog <task> <label> <expected output> <sources...>
# Build with warnings as errors and sanitizers, run, compare the output.
prog() {
    local task=$1 label=$2 want=$3 out; shift 3
    if ! build "t$task" "$@"; then
        fail "$label  (does not compile without errors and warnings)"
        show_errors "$B/t$task.log" 6
        return
    fi
    out=$(cd "$W" && timeout 10 "$B/t$task" 2>&1)
    if [[ $out == "$want" ]]; then
        pass "$label"
    else
        fail "$label  (wrong output or a sanitizer error)"
        grep -v '^=*$' <<<"$out" | head -n 4 | indent
    fi
}

section "Compiler errors and warnings"
prog 1 "1 broken.cpp compiles and prints the sum and the max" \
    $'sum = 20\nmax = 6' "$W/broken.cpp"
prog 2 "2 warnings.cpp: no warnings and correct output" \
    $'3\nABC' "$W/warnings.cpp"
if "$CXX" -std=c++23 -O2 -Wall -Wextra -Werror -fsyntax-only "$W/warnings.cpp" 2>/dev/null \
    && "$CXX" -std=c++23 -O2 -Wall -Wextra -Werror -c "$W/warnings.cpp" -o "$B/w.o" 2>/dev/null; then
    pass "2 warnings.cpp: no warnings with -O2 also"
else
    fail "2 warnings.cpp: no warnings with -O2 also  (-O2 finds more problems, try it)"
fi

section "Sanitizers"
prog 3 "3 asan.cpp: no AddressSanitizer errors" \
    $'first = 70\naverage = 82' "$W/asan.cpp"
prog 4 "4 ubsan.cpp: no undefined behaviour, correct results" \
    $'5! = 120\n13! = 6227020800\n20! = 2432902008176640000' "$W/ubsan.cpp"

section "Headers and linking"
prog 5 "5 multi/: main.cpp and report.cpp compile and link" \
    $'area = 12\narea = 10\nbig = 100\ncalls = 3' "$W/multi/main.cpp" "$W/multi/report.cpp"

section "Debugger"
answer q6 2834556228 "6 the value that step() returns when i is 37"
answer q7 23         "7 the code that fail_hard() gets"
answer q8 775        "8 the index i in validate() at the crash"

section "Compiler options"
f=$W/answers/q9
if [[ ! -s $f ]]; then
    fail "9 the compile command  (missing answers/q9)"
else
    miss=()
    for opt in 'g\+\+' '-std=c\+\+23' '-Wall' '-Wextra' '-Werror' '-g' 'app\.cpp' '-o +app'; do
        grep -qE -- "(^|\s)$opt(\s|$)" "$f" || miss+=("${opt//\\/}")
    done
    if [[ ${#miss[@]} -eq 0 ]]; then pass "9 the compile command"
    else fail "9 the compile command  (missing: ${miss[*]})"; fi
fi

finish
