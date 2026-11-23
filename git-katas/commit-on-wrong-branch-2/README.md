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

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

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

