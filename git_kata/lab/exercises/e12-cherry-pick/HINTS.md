# Hints: cherry-pick

1. `git log --oneline develop` to find the hash, then `git cherry-pick HASH`.
2. `git cherry-pick -x HASH` adds `(cherry picked from commit ...)`. To
   redo task 1: `git reset --hard HEAD~1`, then pick both with `-x`.
3. `git cherry -v release-1.x develop`: `-` means "an equivalent commit
   is already there", `+` means "missing".
4. A range `A..B` means "after A, up to B". `git cherry-pick
   STEP1~1..STEP3` (or `STEP1^..STEP3`).
5. `git cherry-pick HASH`, fix `app.cfg`, `git add app.cfg`,
   `git cherry-pick --continue`. (`--abort` cancels.)
6. `git cherry-pick -n A B` (`--no-commit`) applies both changes to the
   index without committing. Then one `git commit`.
