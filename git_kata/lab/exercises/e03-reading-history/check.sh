#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
R=$P/app
g() { sgit -C "$R" "$@"; }

check_cmd q1 'notes\.md.*->.*docs/notes\.md' "1 the renamed file (old -> new)"
check_output q2 deploy.sh "2 only the file mode changed"
check_output q3 logo.png "3 the binary file"
check_output q4 settings.ini "4 only whitespace changed"
check_output q5 "small tiny" "5 the word changed in README.md (old new)"

start=$(g diff server.py | grep -m1 '^@@' | sed -E 's/^@@ -[0-9,]+ \+([0-9]+).*/\1/')
check_output q6 "$start" "6 where the server.py hunk starts in the new file"

check_output q7 "$(g shortlog -sn HEAD | head -n1 | cut -f2)" "7 the author with the most commits"
check_hash q8 "$(g log -S TIMEOUT --format=%H | tail -n1)" "8 the commit that introduced TIMEOUT"
check_output q9 "$(g log --format=%s -- config/)" "9 subjects of the commits that changed config/"

deploy=$(g log --format=%H --grep='^Add deploy script$')
check_output q10 "$(g show "$deploy:settings.ini")" "10 settings.ini as it was in 'Add deploy script'"

check_output q11 "$(g blame --line-porcelain -L '/^    return ""/,+1' HEAD -- server.py | sed -n 's/^author //p')" \
    "11 who last changed the line 'return \"\"' in server.py"
check_output q12 "$(g log -i --grep=fix --format=%h | wc -l)" "12 commits with 'fix' in the message"

logo=$(g log --format=%H --grep='^Add logo$')
check_sorted q13 "$(g diff --name-only "$logo" HEAD)" "13 files changed since 'Add logo'"
check_output q14 "$(g log --author=Grace --format=%h | wc -l)" "14 commits by Grace"

# the questions are about reading, nothing should change
check_git "$R" "$(printf ' M README.md\n M deploy.sh\nR  notes.md -> docs/notes.md\n M logo.png\n M server.py\n M settings.ini')" \
    "the repository is still as set up (only reading in this exercise)" status --porcelain

finish
