# Learn: moving commits to the right branch

The tools for this challenge, all from earlier exercises:

| Tool | Exercise | Used for |
|------|----------|----------|
| `git stash` / `git stash pop` | e13 | park uncommitted work while you move branches |
| `git branch NAME` | e07 | give the current commits a name before moving away |
| `git reset --hard X` | e05 | move a branch back (only for unpushed commits) |
| `git cherry-pick X` | e12 | copy single commits to another branch |
| `git rebase --onto NEW OLD BRANCH` | e10 | move a range of commits, leaving some out |

## The key idea

Commits don't belong to a branch. A branch is a pointer, and the
commits it "contains" are simply those reachable from it. So "moving
commits to another branch" means:

1. make sure some branch points to the commits you want to keep
   (`git branch feature/cart`), then
2. move the other branch back (`git reset --hard origin/main`).

Nothing is copied and nothing is lost: the commits just have a
different name now.

```
before:  O ← S ← K1 ← K2 ← K3        main (origin/main = O)

git branch feature/cart
git reset --hard origin/main

after:   O                            main
          ↖
           S ← K1 ← K2 ← K3           feature/cart
```

If some of the commits belong elsewhere (S here), cut them out with
`rebase --onto` or build the branch from scratch with `cherry-pick`.

## Before and after

- `git log --oneline --graph --all` before you start, and after each
  step.
- If something goes wrong: `git reflog` (e16) knows where every branch
  was.
- Only rewrite commits that are **not pushed**. If they were pushed to
  main, use `git revert` there instead.
