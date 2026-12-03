# Hints: stash

1. `git stash push -u -m "half-done login"`. `-u` (`--include-untracked`)
   takes new files too.
2. `git switch main`, edit, `git commit -am "Fix urgent bug"`.
3. `git switch feature/login && git stash pop --index`. Without
   `--index`, the staged change comes back unstaged.
4. `git stash list`: `stash@{0}` is the newest.
5. `git stash apply stash@{1}` applies and keeps it. `git stash drop
   stash@{N}` deletes; after a drop the numbers of older stashes change,
   so look at the list again.
6. `git stash show --name-only stash@{N}` (`-p` shows the diff).
7. `git stash branch fix-from-stash stash@{0}`
8. `git stash push b.py` (or `git stash push -- b.py`).
