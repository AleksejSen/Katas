# Hints: remotes

1. `cd ~/practice/e15 && git clone server.git mine && cd mine`
2. `git remote -v > ~/answers/e15/q2`
3. `git branch -r`
4. `git switch develop`: when a remote-tracking branch of that name
   exists, git creates the local branch and sets it to track. (Long form:
   `git switch -c develop --track origin/develop`.)
5. `git add`, `git commit`, `git push`. `main` already tracks
   `origin/main` after a clone.
6. `git push 2> ~/answers/e15/q6` captures the error output. Look for
   `[rejected]`.
7. `git pull --rebase` fetches and replays your commit on top of Grace's.
   Then `git push`.
8. `git fetch`, then `git log --format=%s main..origin/main`. Then
   `git merge --ff-only origin/main` (or `git pull`).
9. `git switch feature/grace` (git sets up tracking, as in task 4).
10. `git push origin --delete old-branch`. Your clone still remembers
    `origin/old-branch` until `git fetch --prune`.
11. `git remote add upstream ~/practice/e15/upstream.git`, then
    `git fetch upstream`.
12. `git switch -c feature/mine main`, commit, `git push -u origin feature/mine`.
13. `git commit --amend -m "..."`, then `git push --force-with-lease`.
