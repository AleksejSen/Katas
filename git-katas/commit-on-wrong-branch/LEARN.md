# Learn: commit-on-wrong-branch

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Branches are just movable labels.** `master` and `quickfix` are pointers to commits. Creating, moving (`reset`) or deleting a branch only changes the label, never the commits themselves.
- **Rebase rewrites commits.** Rebasing `master` onto `quickfix` creates a *new* B (often written B') whose parent is C. That is why the note says B before and after cannot be the same commit.
- **Three kinds of reset.** `reset` always moves the branch. `--soft`, `--mixed` and `--hard` only decide what happens to the staging area and the working directory.
- **Fast-forward.** When one branch is directly ahead of another, merging just moves the label forward. No merge commit is needed.
- **Keep shared history stable.** The aim is to push only C, which is finished, while you keep working on B locally on its own branch.

## Commands

### `git log --oneline --graph --all`

Draws every branch as a compact graph so you can see where `master`, `quickfix` and `HEAD` point.

### `git switch <branch>`

Moves `HEAD` to another branch and updates the working directory to match.

```bash
git checkout <branch>   # older
git switch master
```

### `git rebase <branch>`

Replays the commits on your current branch that are not in `<branch>` on top of `<branch>`, creating new copies with new hashes, then moves your branch to the last copy. Example: while on `master`, `git rebase quickfix` puts B on top of C.

```bash
git rebase <upstream>
```

### `git branch <name>`

Creates a new branch pointing at the current commit (or `<ref>`) **without** switching to it.

```bash
git branch <name> <ref>
git branch changes-including-B
```

### `git reset <ref>`

Moves the current branch to `<ref>`. `--soft` keeps the undone changes staged, `--mixed` keeps them in the working directory but unstaged, and `--hard` throws them away.

Variants: `--soft`, `--mixed` (default), `--hard`

```bash
git reset --soft HEAD~
```

### `git branch -d <name>`

Deletes a branch label (not the commits). `-d` refuses if the branch's commits are not merged into the current branch. `-D` deletes it anyway.

Variants: `-D` (force)

### `git merge <branch>`

Joins `<branch>` into the current branch. If the current branch is an ancestor of `<branch>`, this is a **fast-forward**: the label just moves forward and no merge commit is made.

### `git push`

Uploads `master` to the remote. There is no remote in this exercise, so you cannot actually run it here.

## Real-world use

- You started an urgent fix on a branch based on the wrong commit, or committed things in the wrong order, and want to publish only the finished part.
- Splitting work in progress into "ready to push" and "still working" by putting a temporary branch label on the unfinished commits.
- Safety tip: rebasing and resetting are safe for commits you have not pushed. Never rewrite commits that others have already pulled. Before risky operations, create a backup branch (`git branch backup`). If something goes wrong, `git reflog` shows where your branches used to point.
