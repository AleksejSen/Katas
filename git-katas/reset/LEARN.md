# Learn: Git katas: Git reset

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Three trees:** git juggles three versions of your files: the **HEAD** commit (last commit on the branch), the **index / staging area** (what will go into the next commit) and the **working directory** (the files on disk). `reset` modes differ only in how many of these they update (see "Further explanation" in [README.md](README.md)).
- **Soft / mixed / hard:** `--soft` changes only HEAD; `--mixed` changes HEAD and index; `--hard` changes all three. The more trees you reset, the more uncommitted work you can lose.
- **Reset rewrites history; revert does not:** reset moves the branch pointer back, so commits disappear from `git log`. Revert adds a new commit. Use reset only for local, unpushed commits.
- **Nothing is lost immediately:** commits "removed" by reset are still in the repository and visible in `git reflog` for a while (90 days by default for reachable reflog entries, 30 for unreachable). Uncommitted changes wiped by `--hard`, however, are gone.
- **Untracked files survive `--hard`:** reset only touches files git tracks; that is why files that became untracked after a mixed reset are still there afterwards.

## Commands

### `git log --oneline`

Shows the commits reachable from `HEAD`, one per line. Use it after each reset to see the branch pointer move back.

```bash
git log --oneline --all
```

### `git status`

Shows what is staged (in the index), what is modified but unstaged, and what is untracked. This is how you "see your stage".

```bash
git status -s
```

### `git reset --soft <commit>`

Moves the current branch (and `HEAD`) to `<commit>`. The staging area and working directory are **not** touched, so the changes from the undone commits appear as staged, ready to be committed again.

```bash
git reset --soft HEAD~1
```

### `git reset --mixed <commit>`

Moves the branch **and** resets the staging area to match `<commit>`. Your files stay as they are, so the undone changes show up as unstaged / untracked. `git reset <file>` (or the modern `git restore --staged <file>`) only unstages a file.

```bash
git reset HEAD~1   # mixed is the default
git reset <file>
```

### `git reset --hard <commit>`

Moves the branch, resets the staging area **and** overwrites tracked files in the working directory. Uncommitted changes to tracked files are lost. Untracked files are left alone.

```bash
git reset --hard HEAD~1
```

### `git revert <commit>`

Creates a new commit that undoes the changes of `<commit>`. History is not rewritten.

Variants: `--no-edit`

```bash
git revert HEAD~1
```

### `git commit --amend`

Replaces the last commit with a new one that includes what is currently staged (and/or a new message). It is a shortcut for "soft reset one commit and commit again".

```bash
git commit --amend --no-edit
```

### `git reflog`

Lists where `HEAD` has been. Use it to find a commit SHA after a reset "lost" it, then `git reset --hard <sha>` to go back.

`HEAD~1` means "the parent of the commit `HEAD` points to"; `HEAD~3` is three commits back.

## Real-world use

- `git reset --soft HEAD~3` then `git commit` is a quick way to squash your last three local commits into one.
- `git reset <file>` / `git restore --staged <file>` unstages something you added by mistake; `git reset --hard` throws away a failed experiment.
- Only reset commits that you have not pushed. For shared history use `git revert`. If you did reset a pushed branch of your own, push with `git push --force-with-lease`, and run `git status` / `git stash` before any `--hard` reset so you don't lose uncommitted work.
