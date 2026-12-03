#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
R=$P/assets
g() { sgit -C "$R" "$@"; }
pointer() { g cat-file -p "$1" 2>/dev/null | head -n1 | grep -q '^version https://git-lfs'; }

[[ $(sgit config --global filter.lfs.process) == *"git-lfs filter-process"* ]] \
    && pass "1 git lfs is installed for your user" || fail "1 git lfs is installed for your user"

all=1; n=0
for c in $(g rev-list main -- video.bin); do
    g cat-file -e "$c:video.bin" 2>/dev/null || continue
    n=$((n + 1)); pointer "$c:video.bin" || all=0
done
(( n > 0 && all )) && pass "2 video.bin is an LFS pointer in every commit (history migrated)" \
                   || fail "2 video.bin is an LFS pointer in every commit (history migrated)"
check_git "$R" "Initial commit
Add intro video
Update README
Track design files with LFS
Add design" "2-4 the commits (old ones rewritten, two new)" log --reverse --format=%s main

g show main:.gitattributes 2>/dev/null | grep -qE '^\*\.psd filter=lfs' \
    && pass "3 .gitattributes sends *.psd to LFS" || fail "3 .gitattributes sends *.psd to LFS"
pointer main:design.psd && pass "4 design.psd is committed as an LFS pointer" || fail "4 design.psd is committed as an LFS pointer"
[[ $(stat -c %s "$R/design.psd" 2>/dev/null) == "$(cat "$STATE/psd_size")" ]] \
    && pass "4 ... while the real file is in your working directory" || fail "4 ... while the real file is in your working directory"

grep -q design.psd "$A/q5" 2>/dev/null && grep -q video.bin "$A/q5" \
    && pass "5 git lfs ls-files" || fail "5 git lfs ls-files (missing ~/answers/e23/q5?)"

[[ $(sgit -C "$P/server.git" rev-parse main) == "$(g rev-parse main)" ]] \
    && pass "6 main is pushed to server.git" || fail "6 main is pushed to server.git"
(( $(find "$P/server.git/lfs/objects" -type f 2>/dev/null | wc -l) >= 2 )) \
    && pass "6 ... with the LFS files" || fail "6 ... with the LFS files"

C=$P/clone2
if [[ $(stat -c %s "$C/design.psd" 2>/dev/null) == "$(cat "$STATE/psd_size")" ]] && \
   (( $(stat -c %s "$C/video.bin" 2>/dev/null || echo 0) == 1500000 )); then
    pass "7 clone2 has the real design.psd and video.bin"
else
    fail "7 clone2 has the real design.psd and video.bin"
fi

check_word q8 'pointer|a pointer|pointer file|pointers' "8 what git itself stores for an LFS file"

finish
