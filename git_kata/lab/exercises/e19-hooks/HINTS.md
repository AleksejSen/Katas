# Hints: hooks

1. `mkdir .githooks && git config core.hooksPath .githooks`. Look at
   `.git/hooks/*.sample` for examples of every hook.
2. Staged file names: `git diff --cached --name-only --diff-filter=ACM
   -- '*.py'`. Check the **staged** content, not the file on disk:
   `git show ":$f" | grep -q DEBUG`. Exit 1 to refuse.
3. Git passes the path of the message file as `$1`:
   `head -n1 "$1" | grep -qE '^(feat|fix|docs|chore): .+'`.
4. pre-push reads lines from stdin:
   `LOCAL_REF LOCAL_SHA REMOTE_REF REMOTE_SHA`. The commits being pushed
   are `REMOTE_SHA..LOCAL_SHA` (for a new branch REMOTE_SHA is all zeros:
   use `LOCAL_SHA` alone). `git log --format=%s RANGE | grep -q WIP`.
5. `chmod +x .githooks/*`, then `git add .githooks` and commit. Try a bad
   commit yourself first.
6. `git help commit`, look for "verify".
7. `git help githooks`: the server-side hooks.
