# Learn: Save my commit

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Commits are not deleted by reset**: a branch is just a pointer. `git reset --hard HEAD~3` moved `master` back, but the three newer commits still exist in the object database; they are only unreachable from any branch.
- **The reflog is your safety net**: it records where `HEAD` and each branch pointed over time, so you can find "lost" commit hashes. It is local only (not pushed or cloned) and entries expire (by default 90 days, 30 days for unreachable commits).
- **Reset vs. cherry-pick**: `reset` moves the branch back to the *original* commits (same hashes, full history). `cherry-pick` copies the changes of chosen commits as *new* commits on top of where you are.
- **Garbage collection**: `git gc` only removes objects that are unreachable *and* no longer referenced by the reflog (and older than the prune grace period), so a plain `git gc` will not destroy your lost commits right away.
- **`--hard` is destructive for uncommitted work**: anything in the working directory that was never committed is lost; the reflog only knows about commits.

## Commands

### `git log`

Shows the history reachable from `HEAD` (or all refs with `--all`). Commits that no branch/tag points to are not shown, so after the reset they look "gone".

Variants: `--oneline`, `--all`

### `git reflog`

Lists every position `HEAD` has had in this local repository (commits, resets, checkouts...), newest first. Each entry can be used as `HEAD@{n}`.

Variants: `HEAD@{n}`

```bash
git reflog show <branch>
git reflog
```

### `git reset --hard <commit>`

Moves the current branch (and `HEAD`) to `<commit>`. `--hard` also overwrites the staging area and working directory to match it; `--mixed` resets only the index; `--soft` only moves the branch.

Variants: `--soft`, `--mixed` (default)

```bash
git reset --hard HEAD@{1}
```

### `git cherry-pick <commit>`

Creates a **new** commit on the current branch that applies the same changes as `<commit>`. The new commit has a different hash.

Variants: `A..B` ranges, `--no-commit`

```bash
git cherry-pick 1d33233
```

### `git gc`

Housekeeping: compresses objects and deletes *unreachable* objects that are older than the grace period. Commits still referenced by the reflog count as reachable.

Variants: `--prune=now`

### `git tag`

`initial-commit` is a tag created by setup so you can easily return: `git reset --hard initial-commit`.

## Real-world use

- Recover from a wrong `git reset --hard`, a botched rebase (`git reflog` then `git reset --hard HEAD@{n}`), or a deleted branch (`git switch -c rescued <hash>`).
- Use `git cherry-pick` to copy a single fix to another branch, e.g. a hotfix onto a release branch.
- Safety tip: before risky operations, create a backup branch (`git branch backup`), and never `reset --hard` a branch that others already pulled; prefer `git revert` for shared history.
