# Hints: rebase

1. `git rev-parse feature/a > ~/answers/e10/q1`
2. `git switch feature/a && git rebase main` (or in one go:
   `git rebase main feature/a`).
3. `git switch main && git merge --ff-only feature/a`, then
   `git branch -d feature/a`.
4. `git rebase main` stops at the conflict. During a rebase, `HEAD` is
   the branch you rebase **onto**, and the commit being replayed comes
   after `>>>>>>>`.
5. Edit `config.yml`, `git add config.yml`, `git rebase --continue`. The
   editor opens for the commit message: save and quit. (`git rebase
   --abort` gets you back to where you started.)
6. `git rebase --onto main feature/a feature/b`: take the commits that
   are in feature/b but not in feature/a, and replay them on main.
7. Rebase makes new commits; their parent changed, so their hash did too.
