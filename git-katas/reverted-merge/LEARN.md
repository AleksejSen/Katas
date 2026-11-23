# Learn: Reverted merge

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Revert adds, it does not remove.** `git revert` writes a new commit with the opposite changes. The original commit stays in history.
- **Merge commits have parents.** The merge commit `Merge integrate-library-1.2.4` has parent 1 = `Add feature X` (`master`) and parent 2 = `Use new functionality in mymodule` (the integrate branch). `-m 1` tells revert to go back to the parent 1 content.
- **Reverting a merge undoes the data, not the history.** After the revert, the files look like before the merge, but git still knows that the integrate commits were merged. A later `git merge` computes the merge base and only takes commits that are new since then (here only the bug fix). The old changes, like `module using library-1.2.4`, are **not** brought back.
- **Revert the revert.** To get the old changes back, you revert the revert commit. That re-applies the original merge's changes. After that, merging the branch again brings in the new fix.
- **Merge base.** The merge base is the newest commit that both branches share. Git compares both tips with it to decide what changed. After the first merge, the merge base moves to the tip of the integrate branch at that time.

## Commands

### `git log --oneline --graph --all`

Draws the commit graph so you can find the merge commit and its sha.

Variants: –

### `git revert <sha>`

Creates a **new** commit that undoes the changes of `<sha>`. History is not rewritten, so it is safe on shared branches.

Variants: `--no-edit`

```bash
git revert 1a2b3c4
```

### `git revert -m 1 <merge-sha>`

A merge commit has two parents, so git needs to know which side is the "main line". `-m 1` means: keep the first parent (the branch you were on when merging, here `master`) and undo what the merge brought in from the other branch.

Variants: `-m <parent-number>` / `--mainline`

### `git revert --continue`

After a revert stops on a conflict, resolve the files, `git add` them, and run `--continue` to create the revert commit. `--abort` cancels the revert.

Variants: `--abort`, `--skip`

### `git add <file>`

Marks a conflicted file as resolved (stages its content).

Variants: –

### `git switch <branch>`

Moves `HEAD` to the branch and updates the working directory.

```bash
git checkout <branch>   # older
```

### `git commit -am "<msg>"`

Creates a new commit. Used here to "fix the library" on the integrate branch.

Variants: `-a` stages all modified tracked files

### `git merge <branch>`

Merges `<branch>` into the current branch. It only brings in commits that are **not already** part of the current branch's history.

Variants: `--abort`

### `git reset --hard <sha>`

Moves the current branch to `<sha>` and makes the staging area and working directory match it. Uncommitted changes are lost. removes the last commit from the branch.

Variants: `HEAD~1`, `ORIG_HEAD`

```bash
git reset --hard HEAD~1
```

### `git show <sha>`

Shows a commit's message and the changes it made.

Variants: `--stat`

## Real-world use

- Use `git revert` (and `git revert -m 1` for merges) to undo something that is already on a shared branch such as `main`. It is safe because it does not rewrite history.
- Remember: when you want to re-merge a branch whose merge was reverted, first **revert the revert**, otherwise part of the branch's changes stays missing without any warning.
- Safety: `git reset --hard` throws away commits and uncommitted changes, and rewrites the branch. Use it only on local, not-yet-pushed work. If you reset by mistake, `git reflog` shows where the branch was before.
