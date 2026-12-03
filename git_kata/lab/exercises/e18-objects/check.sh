#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
R=$P/obj
g() { sgit -C "$R" "$@"; }

check_hash q1 "$(g rev-parse main:README.md)" "1 the blob hash of README.md"
check_output q2 "$(g cat-file -p main | head -n1)" "2 the first line of the commit object"
check_output q3 2 "3 the number of parent lines"
check_output q4 "$(g ls-tree main)" "4 the entries of the top tree"
check_output q5 docs/copy-of-readme.md "5 the file that shares README.md's blob"
check_output q6 "$(g rev-parse main:src)" "6 the tree hash of src/"

want=$(printf 'hello kata\n' | git hash-object --stdin)
check_output q7 "$want" "7 the hash of the blob 'hello kata'"
[[ $(g cat-file -t "$want") == blob ]] && pass "7 ... and the blob is stored in the repository" || fail "7 ... and the blob is stored in the repository"

if [[ $(g log -1 --format=%s handmade) == "Made by hand" && \
      $(g rev-parse handmade~1) == "$(g rev-parse main)" && \
      $(g rev-parse handmade:hello.txt) == "$want" && \
      $(g rev-parse handmade:README.md) == "$(g rev-parse main:README.md)" ]]; then
    pass "8 branch handmade: 'Made by hand' on top of main, main's files + hello.txt"
else
    fail "8 branch handmade: 'Made by hand' on top of main, main's files + hello.txt"
fi
[[ $(g branch --show-current) == main ]] && pass "8 you are still on main" || fail "8 you are still on main"

check_output q9 "ref: refs/heads/main" "9 the content of .git/HEAD"
ls "$R"/.git/objects/pack/*.pack &>/dev/null && pass "10 the objects are packed (git gc)" || fail "10 the objects are packed (git gc)"
check_word q11 'snapshot|snapshots|whole file|full file|full copy' "11 how git stores a file version in a commit"

finish
