# Learn: Fast-forward Merge

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Merging always goes *into* the current branch:** you switch to the branch you want to update (`master`), then `git merge` the branch that has the changes (`feature/uppercase`).
- **Fast-forward:** when the current branch is a direct ancestor of the branch being merged (nothing new happened on `master`), git doesn't need to combine anything. It simply moves `master` forward to the same commit as `feature/uppercase`. History stays a straight line and no merge commit is created.
- **Branches are pointers:** after the fast-forward, `master` and `feature/uppercase` point to the same commit. Deleting the feature branch only removes that pointer, the commit stays in `master`'s history.
- **Feature branches:** doing work on a separate branch keeps `master` untouched until the work is finished and ready to be merged.

## Commands

### `git branch <name>`

Creates a branch at the current commit without switching to it. Slashes are allowed and commonly used to group branches (`feature/...`, `fix/...`).

```bash
git branch feature/uppercase
```

### `git switch <name>`

Moves `HEAD` to the branch and updates the working directory to its snapshot. `git switch -c <name>` (older: `git checkout -b <name>`) creates and switches in one step.

```bash
git switch feature/uppercase
git switch master              # . Older
git checkout <name>
```

### `git branch` / `git branch -v`

Lists branches; `-v` also shows the short hash and message of the commit each branch points to.

### `git add` / `git commit -m`

Stage the change and record it as a new commit on the current branch.

```bash
git add greeting.txt
git commit -m "Uppercase greeting"
```

### `git log --oneline --graph --all`

Shows all branches as a graph. Before the merge you see `feature/uppercase` one commit ahead of `master` on the same straight line.

### `cat <file>`

Shell command: prints the file content, so you can see which version the current branch has.

```bash
cat greeting.txt
```

### `git diff <branchA> <branchB>`

Shows the changes that turn `branchA`'s snapshot into `branchB`'s snapshot.

```bash
git diff master feature/uppercase
```

### `git merge <branch>`

Brings the commits of `<branch>` into the **current** branch. If the current branch has no commits of its own since the branches split, git just moves the pointer forward ("Fast-forward"), no new commit is created. `--ff-only` refuses to merge unless a fast-forward is possible; `--no-ff` forces a merge commit even when a fast-forward would work.

```bash
git merge feature/uppercase
git merge --ff-only feature/uppercase
git merge --no-ff feature/uppercase
```

### `git branch -d <name>`

Deletes a branch pointer. `-d` only works if the branch is fully merged, so no commits are lost. `-D` force-deletes even unmerged branches.

```bash
git branch -d feature/uppercase
```

## Real-world use

- Fast-forward merges are what you get when you merge a finished feature branch into a `main` that hasn't moved, or when you `git pull` and you have no local commits. Use `git pull --ff-only` / `git merge --ff-only` if you want git to stop instead of silently creating a merge commit.
- Some teams prefer `git merge --no-ff` for feature branches so the history keeps a merge commit that shows where the feature started and ended.
- Clean up with `git branch -d` after merging. Prefer `-d` over `-D`: it refuses to delete a branch whose commits are not merged, protecting you from losing work.
