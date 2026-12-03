#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
R=$P/proj
g() { sgit -C "$R" "$@"; }
at() { g log --format=%H --grep="^$1\$" main | head -n1; }
type_of() { g cat-file -t "refs/tags/$1"; }

check_sorted q1 "v0.9
v1.0-rc1" "1 the tags at the start"

for t in "v1.0 Release prep 1.0 Version 1.0" "v1.1 Release prep 1.1 Version 1.1"; do
    tag=${t%% *}; rest=${t#* }; msg="Version ${tag#v}"; subj=${rest% Version*}
    if [[ $(type_of "$tag") == tag && $(g rev-parse "$tag^{commit}") == "$(at "$subj")" && \
          $(g tag -l --format='%(contents:subject)' "$tag") == "$msg" ]]; then
        pass "2/4 $tag: annotated, on '$subj', message '$msg'"
    else
        fail "2/4 $tag: annotated, on '$subj', message '$msg'"
    fi
done
[[ $(type_of latest) == commit && $(g rev-parse latest) == "$(g rev-parse main)" ]] \
    && pass "3 latest: a lightweight tag on main's last commit" || fail "3 latest: a lightweight tag on main's last commit"
[[ -z $(g tag -l v1.0-rc1) ]] && pass "5 v1.0-rc1 is deleted" || fail "5 v1.0-rc1 is deleted"
check_output q6 "$(g describe main)" "6 git describe for main"
check_output q7 "$(g log --format=%s v1.0..v1.1)" "7 the commits from v1.0 to v1.1"
check_output q8 tag "8 the type of object v1.0 points to"
check_git "$P/origin.git" "v1.0
v1.1" "9 origin has exactly the tags v1.0 and v1.1" tag -l
[[ $(g rev-parse v0.9) == "$(at 'Add feature A')" && $(type_of v0.9) == commit ]] \
    && pass "10 v0.9 moved to 'Add feature A' (still lightweight)" || fail "10 v0.9 moved to 'Add feature A' (still lightweight)"
check_output q11 "$(g tag -l 'v1.*')" "11 the tags matching v1.*"

finish
