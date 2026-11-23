# Learn: rebase branch

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Branches are just pointers:** a branch is a tiny file containing a commit SHA. Creating, moving and switching branches is cheap, which is why git encourages lots of them.
- **Diverged history:** after setup, `master` has "Add readme" and `uppercase` has "Change greeting to uppercase", both on top of "Add content to greeting.txt".
- **Rebase rewrites history:** `git rebase master` replays "Change greeting to uppercase" on top of "Add readme". The old commit is replaced by a new commit with a different SHA, so `uppercase` now looks as if it was started from the newest `master`. The old commit still exists for a while and can be found with `git reflog`.
- **Fast-forward merge:** because `uppercase` now contains everything on `master` plus one commit, merging it into `master` only moves the `master` pointer forward. The history stays a straight line with no merge commit.
- **Rebase vs merge:** merge keeps the true, branching history and adds a merge commit; rebase produces a linear history but changes commit IDs.

## Commands

### `git branch`

Lists local branches; `*` marks the current one.

```bash
git branch -v
```

### `git log`

Shows commit history. `--oneline` gives one line per commit, `--graph` draws the branch structure, `--all` includes every branch instead of only the current one. `git log master` shows the log of `master` without switching to it.

```bash
git log --oneline --graph --all
git log master
```

### `git switch <branch>`

Moves `HEAD` to another branch and updates the working directory to that branch's files.

```bash
git checkout <branch>   # older equivalent
git switch uppercase
```

### `git rebase <base>`

Takes the commits on the current branch that are not on `<base>`, and *replays* them one by one on top of `<base>`. The result is new commits (new SHAs) with the same changes, and the branch pointer is moved to them. while on `uppercase`.

```bash
git rebase --abort
git rebase --continue
git rebase master
```

### `git merge <branch>`

Integrates `<branch>` into the current branch. If the current branch is a direct ancestor of `<branch>`, git just moves the pointer forward (a *fast-forward*) and creates no merge commit. `--ff-only` refuses to do anything else.

```bash
git merge --ff-only <branch>
```

## Real-world use

- Rebase your feature branch on the latest `main` (`git fetch` then `git rebase origin/main`) before opening a pull request, to get a clean, linear history and resolve conflicts on your side.
- Never rebase commits that others have already pulled; it rewrites their history. If you must update a pushed branch after rebasing your *own* feature branch, use `git push --force-with-lease`, not `--force`.
- If a rebase goes wrong, `git rebase --abort` (during the rebase) or `git reflog` + `git reset --hard <old-sha>` (after it) gets you back.
