# Learn: Basic stashing

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Three places for changes.** A file can have changes in the staging area and different changes in the working directory at the same time. In this kata, `file.txt` shows as `MM` and `fix.txt` as ` M`.
- **A stash is a commit.** `git stash` records the staging area and the working directory as commits on the special ref `refs/stash`, and the stash list is that ref's reflog. This is why `git log --all` shows it.
- **Apply does not restore staging by default.** Plain `git stash apply` merges everything back into the working directory as unstaged changes. Use `--index` to rebuild the exact staged and unstaged state.
- **apply vs pop.** `apply` keeps the stash, so you can apply it again. `pop` removes it after a successful apply. Neither one requires you to be on the same commit as when you stashed.
- **Untracked files are not stashed by default.** Use `git stash -u` to include them. In this kata every changed file is already tracked.

## Commands

### `git status`

Shows staged, unstaged and untracked changes. In short format, the first column is the staging area and the second is the working directory, so `MM file.txt` means "modified and staged, then modified again".

```bash
git status -s
```

### `git diff`

`git diff` compares the working directory with the staging area (unstaged changes). `--staged` compares the staging area with HEAD (what you are about to commit). `git diff master` (or `HEAD`) compares the working directory with that commit, so it shows staged and unstaged changes together.

```bash
git diff --staged   # also
git diff master
git diff HEAD
```

### `git stash`

Saves your staged and unstaged changes to tracked files as a special commit on `refs/stash`, then resets the working directory and staging area to HEAD. You get a clean tree without losing work.

Variants: `-u` (also stash untracked files)

```bash
git stash push -m "msg"
```

### `git stash list`

Lists the saved stashes, newest first, as `stash@{0}`, `stash@{1}` and so on.

### `git stash show`

Shows which files (or, with `-p`, which changes) a stash contains.

```bash
git stash show -p stash@{0}
```

### `git stash apply`

Re-applies the stashed changes to your current working directory and **keeps** the stash. By default everything comes back **unstaged**.

```bash
git stash apply stash@{1}
```

### `git stash apply --index`

Like `apply`, but it also restores what was staged, so your staged and unstaged split comes back exactly as it was.

### `git stash drop`

Deletes a stash from the list.

```bash
git stash drop stash@{0}
```

### `git stash pop`

Runs `apply` and then `drop` in one step. If applying causes a conflict, the stash is kept.

```bash
git stash pop --index
```

### `git reset --hard HEAD`

Throws away **all** staged and unstaged changes to tracked files. It cannot be undone for uncommitted work, so make sure your work is stashed or committed first.

### `git add` / `git commit`

Stage and record changes. `-a` stages all modified tracked files before committing.

```bash
git commit -am "msg"
```

### `git log --oneline --all --graph`

Shows every ref, including the stash. A stash appears as a small merge-like commit (`WIP on master: ...`) that hangs off the commit you stashed from.

## Real-world use

- An urgent bug or review request comes in while your work is half done. Run `git stash`, switch branch (`git switch hotfix`), fix it, switch back and run `git stash pop --index`.
- Use `git stash` to carry uncommitted changes to another branch: stash, `git switch other-branch`, then `git stash pop`.
- **Safety tips:**
  - Name your stashes with `git stash push -m "what this is"`.
  - Do not leave stashes lying around for weeks; turn long-lived work into a commit on a branch instead.
  - Before running `git reset --hard`, double-check with `git stash list` that your work is saved.
