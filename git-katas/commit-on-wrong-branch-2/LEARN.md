# Learn: Commit on wrong branch II

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **A commit belongs to a branch only because the branch points at it.** "Moving" a commit means copying its change to the right branch (cherry-pick, or stash plus commit) and moving the wrong branch's label back (reset).
- **Reset modes.** `reset --mixed` keeps the undone commit's changes as local modifications (useful together with `stash`). `reset --hard` drops them, which is fine once they are safely copied elsewhere.
- **Stash.** A stash is a temporary commit-like snapshot of your uncommitted work that is not on any branch, so you can carry changes across a branch switch.
- **Conflicts when moving changes.** In this kata, both "first part" (on `new-feature`) and "second part" (on `master`) add a line at the same place, at the end of `myapp.txt`. Moving the second part therefore causes a conflict, which you resolve by keeping both lines.
- **Bringing in the bug fix.** To get `Fix bug` into `new-feature`, either merge `master` into it (keeps history as it happened, adds a merge commit) or rebase `new-feature` onto `master` (linear history, rewrites the feature commits).

## Commands

### `git log --oneline --graph --all`

Shows both branches so you can see which commit sits on the wrong branch.

### `git switch <branch>`

Moves `HEAD` to another branch and updates the working directory. Git refuses if your uncommitted changes would be overwritten.

```bash
git checkout <branch>   # older
```

### `git reset HEAD~1`

Moves the current branch back one commit. With the default `--mixed`, the changes from the removed commit stay in your working directory as unstaged modifications. `--hard` discards them.

Variants: `--soft`, `--mixed` (default), `--hard`

### `git stash`

`stash` saves uncommitted changes on a stack and cleans the working directory so you can switch branches. `pop` re-applies the latest stash and removes it, unless there is a conflict, in which case the stash is kept and you must `git stash drop` it yourself.

```bash
git stash push
git stash list
git stash pop
git stash drop
```

### `git cherry-pick <commit>`

Replays the change introduced by `<commit>` as a new commit on the current branch. picks the commit at the tip of `master`.

Variants: `--continue`, `--abort`

```bash
git cherry-pick master
```

### `git add <file>`

After fixing a conflict, marks the file as resolved.

### `git merge <branch>`

Joins another branch into the current one, creating a merge commit when the histories have diverged.

### `git rebase <branch>`

Replays your current branch's commits on top of `<branch>`, which gives a linear history.

## Real-world use

- You forgot to switch branches before committing, which is very common after a hotfix. Fix it right away, before pushing.
- Before switching branches with unfinished work, `git stash` (or a quick work-in-progress commit) keeps you from losing changes.
- Safety tip: only `reset` commits off a branch you have not pushed yet. If the wrong commit is already on a shared `master`, use `git revert` there instead. Rebase your feature branch only if nobody else is working on it; otherwise merge.
