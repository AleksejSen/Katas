# Learn: Restoring files

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Three trees**: `HEAD` (last commit), the **index/staging area** (what the next commit will contain), and the **working directory** (your files on disk). `git restore` copies file content between them.
- **Default source**: plain `git restore` restores the working directory from the index; `--staged` restores the index from `HEAD`; `-s` lets you pick any commit as the source.
- **Restore never changes history**: no commits are created, moved or removed, and `HEAD`/branches stay where they are.
- **Discarding is permanent**: uncommitted working-directory changes you overwrite with `git restore` are not in any commit, so Git cannot bring them back.

## Commands

### `git status`

Shows staged changes ("Changes to be committed"), unstaged changes ("Changes not staged for commit") and untracked files. It also suggests the right `git restore` command.

Variants: `-s`

### `git log --oneline`

Compact history, one commit per line, with tags and branches shown next to commits.

Variants: `--decorate`

### `git restore <file>`

Overwrites the file in the **working directory** with the version from the **staging area** (index). Your unstaged changes to that file are thrown away.

```bash
git restore foo.txt
```

### `git restore --staged <file>`

Resets the file in the **staging area** to the version in `HEAD` ("unstage"). The working directory is not touched, so your edit is still there.

```bash
git restore --staged bar.txt
```

### `git restore --staged --worktree <file>`

Does both at once: the file goes back to the `HEAD` version in index and working directory.

Variants: `-SW`

### `git restore -s <commit> <file>`

Takes the file content from any commit/tag/branch and puts it in the working directory (index unchanged unless you add `--staged`).

Variants: `--source=<commit>`

```bash
git restore -s v1.0.0 foo.txt
```

### Older equivalents

You will still see the older commands in tutorials and answers online:

```bash
git checkout -- <file>          # = git restore <file>
git reset HEAD <file>           # = git restore --staged <file>
git checkout v1.0.0 -- <file>   # = git restore -s v1.0.0 --staged --worktree <file>
                                #   (checkout updates the index too)
```

## Real-world use

- `git restore --staged <file>` when you staged something by accident (e.g. with `git add .`).
- `git restore <file>` to throw away experimental edits; `git restore -s main -- path/` to grab a file or folder from another branch.
- Safety tip: run `git diff <file>` before `git restore <file>`, or `git stash` if you might want the changes later; discarded working-directory changes cannot be recovered.
