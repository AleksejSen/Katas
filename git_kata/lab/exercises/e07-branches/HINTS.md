# Hints: branches

1. `git branch` marks the current branch with `*`. Also the first line
   of `git status`.
2. `git branch --merged main`
3. `git log --oneline main..feature/login` lists them;
   `git rev-list --count main..feature/login` counts them.
4. `git switch main`, then `git switch -c feature/search`. (Old style:
   `git checkout -b`.)
5. `git branch hotfix HASH`. `git branch NAME START` creates without
   switching.
6. `git branch -m OLD NEW`
7. `git branch -d bugfix`
8. `git rev-parse spike > ~/answers/e07/q8`
9. `git branch -D spike` (capital D = force).
10. `git switch --detach HASH` (or `git checkout HASH`), then
    `git status | head -n1 > ~/answers/e07/q10`.
11. After the commit, `git switch -c experiment-1.0` creates a branch
    right where you are. (`git branch experiment-1.0` works too.)
12. `git switch main`
