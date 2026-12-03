# Hints: lost work

- `git reflog` shows every place HEAD has been, including before the
  reset. `git reset --hard HEAD@{N}` (or the hash) brings main back.
- The deleted branch: its commit was made while HEAD was on it, so
  HEAD's reflog lists it (`commit: Draft an alternative ending`).
  `git branch alt-ending HASH`.
- A dropped stash is not in any reflog any more. But the commit still
  exists, unreachable: `git fsck --unreachable --no-reflogs | grep commit`.
  Look at each with `git show HASH`; a stash commit's message starts with
  `On main: ...`.
- `git stash branch rescued-notes HASH` makes a branch and applies a
  stash commit by hash. Then commit `notes.txt` there.
