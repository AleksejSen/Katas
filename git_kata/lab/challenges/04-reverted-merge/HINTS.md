# Hints: the reverted merge

- Why the plain merge fails: the original feature commits are already
  in `main`'s history (through the merge). Git only brings in commits
  that are **not** there yet: the fix. The revert commit, which removed
  the feature's changes, stays in effect.
- So undo the undo: `git revert REVERT_HASH` re-applies everything the
  merge brought. Find it with `git log --oneline`
  (`Revert "Merge branch 'feature/payments'"`).
- Then `git merge feature/payments` brings the fix on top.
- `cat payments.py api.py` to check, then `git push`.
