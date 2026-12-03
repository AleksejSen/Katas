# Solution: hooks

```bash
cd ~/practice/e19/app
mkdir .githooks
git config core.hooksPath .githooks

cat > .githooks/pre-commit <<'SH'
#!/bin/sh
# Refuse commits where a staged .py file contains DEBUG.
for f in $(git diff --cached --name-only --diff-filter=ACM -- '*.py'); do
    if git show ":$f" | grep -q DEBUG; then
        echo "pre-commit: $f contains DEBUG" >&2
        exit 1
    fi
done
SH

cat > .githooks/commit-msg <<'SH'
#!/bin/sh
# $1 is the file with the commit message.
if ! head -n1 "$1" | grep -qE '^(feat|fix|docs|chore): .+'; then
    echo "commit-msg: start the subject with feat:, fix:, docs: or chore:" >&2
    exit 1
fi
SH

cat > .githooks/pre-push <<'SH'
#!/bin/sh
# stdin: <local ref> <local sha> <remote ref> <remote sha>, one line per ref
zero=0000000000000000000000000000000000000000
while read -r local_ref local_sha remote_ref remote_sha; do
    [ "$local_sha" = "$zero" ] && continue             # deleting a branch
    if [ "$remote_sha" = "$zero" ]; then
        range=$local_sha                               # new branch: all its commits
    else
        range=$remote_sha..$local_sha
    fi
    if git log --format=%s "$range" | grep -q WIP; then
        echo "pre-push: refusing to push WIP commits" >&2
        exit 1
    fi
done
SH

chmod +x .githooks/*

# try them
echo 'print("DEBUG")' > try.py && git add try.py
git commit -m "feat: try" || echo "blocked, good"
git rm -q --cached try.py && rm try.py
git commit --allow-empty -m "random message" || echo "blocked, good"

git add .githooks
git commit -m "chore: add git hooks"
git push

echo --no-verify > ~/answers/e19/q6
echo pre-receive > ~/answers/e19/q7
```
