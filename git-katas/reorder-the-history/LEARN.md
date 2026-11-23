# Learn: reorder-the-history

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **The todo list is a recipe.** In the `git rebase -i` editor, the lines run **top to bottom, oldest first**. This is the opposite of `git log`, which shows the newest commit first. Reordering lines reorders history.
- **Rebasing rewrites commits.** Every replayed commit gets a new hash, because its parent changed. Commits that end up with the same parent and content keep their hash (here, `file1` usually does).
- **Conflicts depend on overlap.** Each commit in this kata adds a different file, so any order applies cleanly. When commits touch the same lines, reordering them can cause conflicts.
- **Refs and tags as bases.** `START` is an annotated tag on the initial commit, so `git rebase -i START` means "everything after the initial commit". `HEAD~9` (nine commits back from HEAD) would select the same range.
- **Undoing a rebase.** The commits from before the rebase are still listed in `git reflog`, and `ORIG_HEAD` points at the old tip, so `git reset --hard ORIG_HEAD` undoes a rebase you just finished.

## Commands

### `git log --oneline --graph`

Prints history with one line per commit, newest first, and draws the branch structure. `--decorate` also shows branch and tag names such as `START` and `origin/master`.

Variants: `--decorate`, `--all`

### `git reflog`

Lists where HEAD (or a branch) has pointed, newest first. It is the same as `git log -g --abbrev-commit --pretty=oneline`. After a rebase it still lists the commits from before the rebase.

```bash
git reflog show master
```

### `git rebase -i <base>`

Opens a "todo list" in your editor with every commit after `<base>`, **oldest first**. You can reorder, drop or edit the lines. Git then replays the commits on top of `<base>` in the new order, creating new commits, and moves the branch to the result.

```bash
git rebase -i START
git rebase -i HEAD~9
```

### `git rebase --continue` / `--abort` / `--skip`

If a rebase stops (because of a conflict or an `edit` step), `--continue` resumes it after you have fixed things, `--abort` returns everything to how it was before the rebase, and `--skip` drops the current commit.

### `git reset --hard <commit>`

Moves the branch to `<commit>` and overwrites the staging area and working directory. Use it to undo a finished rebase, using a hash taken from the reflog.

```bash
git reset --hard ORIG_HEAD
git reset --hard master@{1}
```

### `git status -sb`

Short status that includes how far you are ahead of or behind `origin/master`.

## Real-world use

- Before opening a pull request, reorder your local commits so related changes sit together and the story is easy to review.
- Combine reordering with `squash`/`fixup` to put a "fix typo" commit right after the commit it fixes, and melt it in.
- **Safety:** only reorder commits that you **have not pushed** to a shared branch (here, everything after `origin/master`). If you rewrite pushed commits on your own branch, update the remote with `git push --force-with-lease`.
