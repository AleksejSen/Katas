# Learn: 3-Way Merge

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Diverged branches:** after you commit on `greeting` *and* on `master`, each branch has a commit the other doesn't have. A fast-forward is no longer possible, because `master` can't just slide forward without losing its own commit.
- **Three-way merge:** git compares three snapshots: the **merge base** (the common ancestor, "Add content to greeting.txt"), the tip of the current branch (`master`) and the tip of the branch being merged (`greeting`). Changes made on either side relative to the base are combined. You can see the base with `git merge-base master greeting`.
- **Merge commit:** the result is stored in a new commit with **two parents** (the previous `master` tip and the `greeting` tip). `git log --graph` shows the two lines joining at this commit.
- **Conflicts only happen when both sides change the same lines:** here `greeting` changes `greeting.txt` and `master` adds `README.md`, so git combines them automatically.

## Commands

### `git switch -c <name>`

Creates a branch at the current commit and switches to it (same as `git branch greeting` + `git switch greeting`).

```bash
git switch -c greeting     # . Older
git checkout -b greeting
```

### `git switch <name>`

Moves `HEAD` to the branch and updates the working directory to that branch's snapshot.

```bash
git switch master     # . Older
git checkout master
```

### `git branch` / `git branch -v`

Lists branches (`*` marks the current one); `-v` shows the commit each branch points to.

### `git add` / `git commit -m`

Stage changes and record them as a new commit on the current branch.

```bash
git add greeting.txt
git add README.md
git commit -m "..."
```

### `git log --oneline --graph --all`

Shows every branch as a graph. Here it shows the history forking into two lines, and after the merge joining back together.

### `git diff <branchA> <branchB>`

Shows changes that turn `branchA`'s snapshot into `branchB`'s. Note this compares the two **tips**, so changes made on `master` (README.md) appear as deletions. Use `git diff master...greeting` (three dots) to see only what `greeting` changed since the branches split.

```bash
git diff master greeting
```

### `git merge <branch>`

Merges `<branch>` into the current branch. Because both branches have new commits, git performs a **three-way merge** and creates a merge commit; it opens your editor with the default message `Merge branch 'greeting'` (save and close to accept). `--no-edit` accepts the default message without opening the editor. `git merge --abort` cancels a merge that stopped on conflicts.

```bash
git merge greeting
git merge --no-edit greeting
```

### `git branch -d <name>`

Deletes the branch pointer once it is merged. The commits stay reachable through the merge commit.

```bash
git branch -d greeting
```

## Real-world use

- This is the normal result of merging a feature branch (or a pull request) into `main` after other work has landed there in the meantime.
- If the merge stops with conflicts, edit the conflicted files, `git add` them and run `git commit` (or `git merge --continue`). Use `git merge --abort` to go back to the state before the merge.
- Alternative: instead of a merge commit you can `git rebase master` on the feature branch to get a linear history. Only rebase branches that you haven't shared; never rewrite history that others have already pulled, and if you must push rewritten history, use `git push --force-with-lease`.
