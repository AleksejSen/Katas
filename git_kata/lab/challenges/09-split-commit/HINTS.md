# Hints: split the big commit

- It's the last commit, so you don't even need a rebase:
  `git reset HEAD~1` undoes the commit and keeps all changes in your
  files (unstaged).
- `parser.py` holds changes for two commits. `git add -p parser.py`
  (e02) lets you stage the fix hunk (`y`) without the `describe()` hunk
  (`n`).
- Check each time with `git diff --staged` before you commit.
- For an older commit, the same works inside `git rebase -i` with
  `edit` (e11).
- Save the hash of `Big update` before you start (`git rev-parse HEAD`).
  At the end, `git diff THAT_HASH HEAD` must be empty: same files.
