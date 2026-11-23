# Learn: Rebase Multiple

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Diverged branches.** Setup created `add greetings` on `master`, then three commits (`change 1`, `change 2`, `change 3`) on `incremental-change-merge`, plus a copy of that branch called `incremental-change-rebase`. After that `master` got its own `master change` commit, which changes the same lines. The branches have diverged.
- **Merge = one new commit, history is kept as it happened.** A merge compares both branch tips with their common ancestor (the merge base) and combines all changes in one go. So you resolve all conflicts **once**, in one merge commit with two parents.
- **Rebase = replay each commit.** A rebase re-applies your commits one at a time on top of the new base. Every commit that touches conflicting lines can stop the rebase, so you may resolve conflicts **several times** (here once per commit). The result is a linear history without a merge commit.
- **Conflict markers.** Git writes `<<<<<<<`, `=======` and `>>>>>>>` into the file. Between `<<<<<<<` and `=======` is one side, between `=======` and `>>>>>>>` is the other side. You edit the file to the final content, remove the markers, then `git add` it.
- **"ours" and "theirs" swap during a rebase.** In a merge, `HEAD`/"ours" is your branch. In a rebase, `HEAD` is the base you are replaying onto (`master` + already replayed commits), and "theirs" is your commit being replayed.

## Commands

### `git log --oneline --graph --all`

Shows the commit graph so you can see where branches split and join.

Variants: `--oneline` one line per commit, `--graph` draws the branch lines, `--all` shows all branches (not only the current one)

### `git switch <branch>`

Moves `HEAD` to another branch and updates the working directory and staging area to match it.

```bash
git checkout <branch>                 # older
git switch incremental-change-merge
```

### `git diff`

Without arguments: shows changes in the working directory that are not staged yet (during a conflict it shows the conflicted parts). `git diff master` compares your current files with `master`. `git diff master...HEAD` shows only what your branch changed since it split from `master`.

```bash
git diff master
git diff master...HEAD
git diff --staged
```

### `git merge <branch>`

Joins the history of `<branch>` into the current branch. If both sides changed, it creates a new **merge commit** with two parents. Conflicts are all shown at once. `git merge --continue` (or `git commit`) finishes after you resolve them; `git merge --abort` cancels.

Variants: `--abort`, `--continue`

### `git rebase <base>`

Takes the commits of the current branch that are not in `<base>` and replays them, one by one, on top of `<base>`. Gives a straight-line history but rewrites the replayed commits (new shas). Conflicts are handled one commit at a time.

Variants: `--continue`, `--skip`, `--abort`

### `git status`

Shows the current branch, whether a merge/rebase is in progress, and which files are conflicted (`both modified`, `UU` in short form).

Variants: `-s` / `--short`

### `git add <file>`

After editing a conflicted file, `git add` marks it as resolved.

Variants: –

## Real-world use

- Use **merge** to bring changes from a shared branch into your branch when the branch is already pushed or used by others, or when you want history to show what really happened.
- Use **rebase** to update your own local feature branch with the latest `main`/`master` before opening a pull request, so the history is linear and easy to read. If it gets messy, `git rebase --abort` gets you back to where you started.
- Safety: never rebase commits that other people already have. If you rebase a branch you pushed, push it with `git push --force-with-lease`. Tip: `git config --global rerere.enabled true` makes git remember how you resolved a conflict and re-use that resolution.
