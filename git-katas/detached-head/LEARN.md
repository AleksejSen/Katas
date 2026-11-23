# Learn: Detached head state

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **HEAD is "where you are now".** Normally `HEAD` points at a branch (for example `HEAD -> master`), and the branch points at a commit. When you commit, the branch moves forward.
- **Detached HEAD** means `HEAD` points straight at a commit, not at a branch. It is not an error. You can look around, build and even commit, but no branch will move to include those new commits.
- **Commits made while detached can get lost.** Once you switch away, nothing refers to them (except the reflog for a while), and git may eventually garbage-collect them. Create a branch with `git switch -c <name>` if you want to keep them.
- **Branches are cheap.** Creating `the-beginning` just writes a new label pointing at commit A. No files are copied.

## Commands

### `git status`

Tells you where `HEAD` is. In this kata it says `HEAD detached at <hash>` instead of `On branch master`.

### `git log --oneline --graph --all`

Shows all commits and where every branch and `HEAD` point. `--all` matters here, because plain `git log` only shows history up to the detached commit.

### `git switch <branch>`

Attaches `HEAD` to a branch again and updates the working directory.

```bash
git checkout <branch>   # older
git switch master
```

### `git switch --detach <ref>`

Checks out a specific commit, not a branch, which puts you in detached HEAD on purpose.

```bash
git checkout <ref>           # older
git switch --detach HEAD~3
```

### `git switch -c <name>`

Creates a new branch at the current commit (or at `<ref>`) and switches to it, which turns a detached HEAD back into a normal branch.

```bash
git checkout -b <name>
git switch -c <name> <ref>
git switch -c the-beginning
```

### `git branch <name> <ref>`

Creates a branch at `<ref>` without switching to it.

```bash
git branch the-beginning <hash-of-A>
```

### `HEAD~n`

Relative references: `~3` means "go back three parents". Setup used `git checkout HEAD~3` to detach at commit A.

Variants: `HEAD~3`, `master~3`, `HEAD^`

## Real-world use

- Inspecting an old version or a tag (`git switch --detach v1.0`), for example to reproduce a bug. `git bisect` also works in detached HEAD.
- If you made commits while detached and switched away, `git reflog` shows their hashes so you can rescue them with `git branch rescue <hash>`.
- Tip: read the message git prints when you detach. It tells you how to create a branch if you want to keep your work.
