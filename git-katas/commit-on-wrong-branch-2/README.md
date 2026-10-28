# Git kata: Commit on wrong branch II

## The Story

You develop a new feature on the branch `new-feature`. You have already
implemented the first part of a feature, when you are notified of a critical
bug that has to be fixed right away on the `master` branch.

After the bug fix, you continue to work on the new feature. After you committed
the second part of the feature, you realize that you have done your commit on
the `master` branch instead of the feature branch.

## Setup:

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task

1. Move the faulty commit from the `master` branch to the `new-feature` branch.
2. How would you also bring the bugfix to your feature branch?

## Useful Commands

* `git reset HEAD~1` to move the current branch one step back. This has the consequence of _removing_ the newest commit from a branch
* `git stash` to temporarily save your changes so that you can switch branches
* `git cherry-pick` to add changeset from commit on current branch

## Commands explained

| Command | Useful variants | What it does |
| --- | --- | --- |
| `git log --oneline --graph --all` | | Shows both branches so you can see which commit sits on the wrong branch. |
| `git switch <branch>` | `git checkout <branch>` (older) | Moves `HEAD` to another branch and updates the working directory. Git refuses if your uncommitted changes would be overwritten. |
| `git reset HEAD~1` | `--soft`, `--mixed` (default), `--hard` | Moves the current branch back one commit. With the default `--mixed`, the changes from the removed commit stay in your working directory as unstaged modifications. `--hard` discards them. |
| `git stash` | `git stash push`, `git stash list`, `git stash pop`, `git stash drop` | `stash` saves uncommitted changes on a stack and cleans the working directory so you can switch branches. `pop` re-applies the latest stash and removes it, unless there is a conflict, in which case the stash is kept and you must `git stash drop` it yourself. |
| `git cherry-pick <commit>` | `--continue`, `--abort` | Replays the change introduced by `<commit>` as a new commit on the current branch. Example: `git cherry-pick master` picks the commit at the tip of `master`. |
| `git add <file>` | | After fixing a conflict, marks the file as resolved. |
| `git merge <branch>` | | Joins another branch into the current one, creating a merge commit when the histories have diverged. |
| `git rebase <branch>` | | Replays your current branch's commits on top of `<branch>`, which gives a linear history. |

## Concepts

- **A commit belongs to a branch only because the branch points at it.** "Moving" a commit means copying its change to the right branch (cherry-pick, or stash plus commit) and moving the wrong branch's label back (reset).
- **Reset modes.** `reset --mixed` keeps the undone commit's changes as local modifications (useful together with `stash`). `reset --hard` drops them, which is fine once they are safely copied elsewhere.
- **Stash.** A stash is a temporary commit-like snapshot of your uncommitted work that is not on any branch, so you can carry changes across a branch switch.
- **Conflicts when moving changes.** In this kata, both "first part" (on `new-feature`) and "second part" (on `master`) add a line at the same place, at the end of `myapp.txt`. Moving the second part therefore causes a conflict, which you resolve by keeping both lines.
- **Bringing in the bug fix.** To get `Fix bug` into `new-feature`, either merge `master` into it (keeps history as it happened, adds a merge commit) or rebase `new-feature` onto `master` (linear history, rewrites the feature commits).

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

1. Inspect the situation.

   ```bash
   git log --oneline --graph --all
   ```

   `master` has `Fix bug` and then `Implement second part of feature`. `new-feature` has `Implement first part of feature`. Both start from `Initial commit`.

2. **Option A, cherry-pick:** copy the commit to `new-feature`.

   ```bash
   git switch new-feature
   git cherry-pick master
   ```

   You will get a conflict in `myapp.txt`, because both the first and the second part add a line in the same place. Edit the file so the end reads:

   ```text
   First part of new awesome feature
   Second part of new feature
   ```

   Remove the `<<<<<<<`, `=======` and `>>>>>>>` markers, then:

   ```bash
   git add myapp.txt
   git cherry-pick --continue
   ```

   Then remove the commit from `master`:

   ```bash
   git switch master
   git reset --hard HEAD~1
   ```

   **Option B, reset and stash:** take the commit off `master` first.

   ```bash
   git reset HEAD~1        # master is back at "Fix bug"; the change stays in myapp.txt
   git stash
   git switch new-feature
   git stash pop           # same conflict as above: resolve it the same way
   git add myapp.txt
   git commit -m "Implement second part of feature"
   git stash drop          # pop keeps the stash when it hit a conflict
   ```

3. Check the result.

   ```bash
   git log --oneline --graph --all
   ```

   `master` ends at `Fix bug`, and `new-feature` has the first and second part.

4. Bring the bug fix into the feature branch, using one of these.

   ```bash
   git switch new-feature
   git merge master        # adds a merge commit
   # or
   git rebase master       # replays both feature commits on top of "Fix bug"
   ```

   Afterwards `myapp.txt` on `new-feature` starts with `Some code` (the typo "coode" is fixed) and contains both feature lines.

</details>

## Real-world use

- You forgot to switch branches before committing, which is very common after a hotfix. Fix it right away, before pushing.
- Before switching branches with unfinished work, `git stash` (or a quick work-in-progress commit) keeps you from losing changes.
- Safety tip: only `reset` commits off a branch you have not pushed yet. If the wrong commit is already on a shared `master`, use `git revert` there instead. Rebase your feature branch only if nobody else is working on it; otherwise merge.
