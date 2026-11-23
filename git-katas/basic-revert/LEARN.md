# Learn: Basic revert

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Revert adds, it does not delete:** `git revert` never removes commits. It records a new "undo" commit on top, so history only grows. That is why it is safe to use on history that others already have.
- **Revert any commit, not just the last one:** you can revert an old commit (like "Add credentials to repository") as long as later commits did not touch the same lines; otherwise you get a conflict to resolve, just like a merge.
- **History is forever (sort of):** after reverting, `credentials.txt` is gone from the working directory and from the latest commit, but the original commit still contains it. Anyone with the repository can run `git show` on that commit and read the password.
- **Revert vs reset:** `git reset` moves the branch pointer back and drops commits from the branch (rewriting history); `git revert` keeps history and adds a compensating commit.

## Commands

### `git log --oneline`

Lists commits newest first, one per line (short SHA + message). `--stat` also shows which files each commit touched, handy for finding the commit that added `credentials.txt`.

```bash
git log --oneline --stat
```

### `git revert <ref>`

Creates a **new** commit that applies the exact opposite of the changes in `<ref>`. Existing history is not changed, so it is safe on shared/public branches. It updates the working directory and the staging area to match. `--no-edit` accepts the default message `Revert "<original message>"`.

Variants: `--no-edit`, `--no-commit`

```bash
git revert HEAD
git revert <sha>
```

### `git show <ref>`

Shows a commit's metadata and its diff. `git show <sha>:<path>` prints a file as it was in that commit, which proves old content is still stored in git.

```bash
git show <sha>
git show <sha>:credentials.txt
```

### `cat <file>` / `ls`

Plain shell commands to look at the current file content and the files in the working directory.

`<ref>` can be a SHA (e.g. `fd8b8db`), a branch name, `HEAD` (the current commit) or a relative ref like `HEAD~2` (two commits before `HEAD`).

## Real-world use

- Use `git revert` to undo a bad commit that is already pushed to a shared branch (e.g. a feature that broke production), because it does not force anyone to rewrite their history.
- Reverting a commit with a secret does **not** make the secret safe. Rotate the password/token immediately; purging it from history needs history-rewriting tools (e.g. `git filter-repo`) and a force-push, and copies may already exist elsewhere.
- To revert a merge commit you must tell git which parent is the "mainline": `git revert -m 1 <merge-sha>`.
