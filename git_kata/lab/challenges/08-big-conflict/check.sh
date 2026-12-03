#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"
R=$P/app
g() { sgit -C "$R" "$@"; }
st() { cat "$STATE/$1"; }

[[ $(g log -1 --format=%P main) == "$(st main) $(st release)" ]] && pass "main is a merge of release/2.0 into the old main" || fail "main is a merge of release/2.0 into the old main"
[[ ! -e $R/.git/MERGE_HEAD ]] && clean_tree "$R" && pass "the merge is finished, nothing uncommitted" || fail "the merge is finished, nothing uncommitted"
g grep -qE '^(<<<<<<<|>>>>>>>|=======$|\|\|\|\|\|\|\|)' main && fail "no conflict markers anywhere" || pass "no conflict markers anywhere"

files=$(g ls-tree -r --name-only main | sort | paste -sd' ')
[[ $files == "CHANGES.md app/__init__.py app/config.py app/helpers.py app/main.py" ]] \
    && pass "files: helpers.py (not utils.py), no legacy.py" || fail "files: helpers.py (not utils.py), no legacy.py (got: $files)"

tmp=$(mktemp -d)
g archive main | tar -x -C "$tmp"; chown -R student "$tmp"
if (cd "$tmp" && setpriv --reuid=student --regid=student --init-groups env -i PATH=/usr/bin:/bin python3 -B -c '
from app import config
from app.main import run
from app.helpers import slugify, shout
assert config.VERSION == "2.0" and config.TIMEOUT == 30 and config.RETRIES == 3
assert run() == ("hello-world", "2.0")
assert slugify("  A   B ") == "a-b"
assert shout("hi") == "HI!"') &>/dev/null; then
    pass "the code works: 2.0 settings + RETRIES, fixed slugify in helpers.py, shout()"
else
    fail "the code works: 2.0 settings + RETRIES, fixed slugify in helpers.py, shout()"
fi
rm -rf "$tmp"
check_git "$R" "# Changes
- 2.0: helpers module, longer timeout
- 1.1: slugify handles extra spaces, retries
- 1.0: first release" "CHANGES.md lists 2.0, 1.1, 1.0" show main:CHANGES.md

finish
