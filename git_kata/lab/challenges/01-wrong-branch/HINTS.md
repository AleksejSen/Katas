# Hints: committed on the wrong branch

- Put the uncommitted change aside first: `git stash`.
- A branch is just a name. `git branch feature/cart` creates it **right
  where main is now**, so it already has the cart commits (and the
  search commit below them).
- Moving `main` back: `git reset --hard origin/main` (safe now: the
  commits still have a branch name).
- `feature/cart` must not contain the search commit. It sits between
  `main` and the cart commits: `git rebase --onto main SEARCH_COMMIT
  feature/cart` replays only what comes after it.
- Copy the search commit to `feature/search` with `git cherry-pick`.
- Finally `git switch feature/cart` and `git stash pop`.
