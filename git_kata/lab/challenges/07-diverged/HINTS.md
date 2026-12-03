# Hints: push rejected

- `git fetch` and `git log --oneline --graph --all`: you and
  `origin/main` have diverged.
- A straight line means: replay your commits on top of theirs:
  `git pull --rebase` (or `git fetch` + `git rebase origin/main`).
- The second of your commits conflicts in `checkout.py`. In a rebase,
  the `HEAD` side is the team's code, the other side is your commit
  (e10). Write the version that has both: `sum(items)`, `count()`, the
  import and `pct`.
- `git add checkout.py`, `git rebase --continue`, then
  `python3 -c 'from checkout import total; print(total([100], 10))'`,
  then `git push`.
