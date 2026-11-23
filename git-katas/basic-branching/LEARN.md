# Learn: Basic Branching

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **A branch is just a movable pointer** to a commit (a tiny file in `.git/refs/heads/` containing a hash). Creating a branch is instant and costs almost nothing, no files are copied.
- **`HEAD` is "where you are":** it normally points to a branch. When you commit, the branch that `HEAD` points to moves to the new commit.
- **Switching branches rewrites your working directory** to the snapshot of the target branch. Files committed only on the other branch disappear from disk, and reappear when you switch back. They are not lost, they live in the commit.
- **Branches can diverge:** after committing on both `mybranch` and `master`, the two branches share a common ancestor (the "dummy commit") but each has a commit the other doesn't have.
- **Branches pointing at the same commit look identical:** right after creating `mybranch` (and `second-branch` from the setup), all branches point at the same commit, so switching between them changes nothing in your files.

## Commands

### `git branch`

Without arguments, lists local branches and marks the current one with `*`. `-v` also shows the commit each branch points to, `-a` includes remote-tracking branches.

```bash
git branch
git branch -v
git branch -a
```

### `git branch <name>`

**Creates** a new branch pointing at the current commit. It does **not** switch to it: `HEAD` and your files stay as they are.

```bash
git branch mybranch
```

### `git switch <name>`

Moves `HEAD` to the given branch and updates the working directory and staging area to match that branch's latest commit. Uncommitted changes are carried along if they don't conflict; otherwise git refuses to switch.

```bash
git switch mybranch
git switch master       # . Older equivalent
git checkout mybranch
```

### `git switch -c <name>`

Creates a new branch at the current commit **and** switches to it in one step (same as `git branch mybranch` + `git switch mybranch`).

```bash
git switch -c mybranch     # . Older equivalent
git checkout -b mybranch
```

### `git status`

The first line, `On branch ...`, tells you where `HEAD` is.

### `git add` / `git commit -m`

Stage and commit. The new commit is added to the **current** branch only; that branch pointer moves forward, other branches stay where they are.

```bash
git add file1.txt
git commit -m "Add file1"
```

### `git log --oneline --graph`

Shows history as a graph. Without `--all` you only see commits reachable from `HEAD`; with `--all` you see all branches, with labels such as `(HEAD -> master)` and `(mybranch)`.

Variants: add `--all` to show every branch

### `git diff <branchA> <branchB>`

Shows what changes you would need to apply to the snapshot of `branchA` to get the snapshot of `branchB`.

```bash
git diff mybranch master
```

## Real-world use

- Create a new branch for every feature or bug fix (`git switch -c fix/login-timeout`) so `master`/`main` stays stable and your work can be reviewed and merged separately.
- Commit or stash your work before switching branches; otherwise git may refuse to switch, or carry half-finished changes over to the other branch.
- Use `git log --oneline --graph --all` (or an alias like `git lol`) often to see where all your branches point.
