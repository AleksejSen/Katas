# Hints: the reflog

1. `git reflog` (= `git reflog show HEAD`). Newest entry first.
2. The entry below the reset shows where HEAD was before:
   `HEAD@{1}`. `git reset --hard HEAD@{1}` (or the hash).
3. The branch's own reflog was deleted with it, but HEAD's reflog
   remembers the commits you made while on it. `git reflog | grep
   'Finish feature'`, then `git branch feature HASH`.
4. `git reflog` shows `commit (amend): Add config` and, below it, the
   original `commit: Add config`. `git restore --source=HASH defaults.ini`,
   then add and commit.
5. Each branch has its own reflog: `git reflog feature`.
   `feature@{1}` is where feature was before its last change.
   `git reset --hard feature@{1}` while on feature. (`ORIG_HEAD` would
   work right after a rebase, too.)
6. `git help config`, search for `gc.reflogExpire`.
7. Think: does anyone else need your diary?
