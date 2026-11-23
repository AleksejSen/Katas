# Learn: Master based workflow

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Remote and `origin`.** A remote is another copy of the repository that you push to and fetch from. `git clone` names it `origin` by default. Here the "remote" is just a folder (`fake-remote-repository`) next to your clone.
- **Remote-tracking branches.** `origin/master` is your local, read-only snapshot of where `master` was on the remote the last time you talked to it (clone, fetch, pull or push). `git status` compares against this snapshot, so run `git fetch` to update it.
- **Ahead, behind, diverged.** Ahead = you have commits the remote doesn't have. Behind = the remote has commits you don't have. Diverged = both, which is what happens when Fitzgerald pushes before you.
- **Push only fast-forwards.** By default, a push is accepted only if the remote branch is an ancestor of what you push (a fast-forward). If someone else pushed first, you must integrate their work (merge or rebase) before you push.
- **Master based (centralized) workflow.** Everyone commits on `master` and pushes to the same `master` on the shared remote. Simple, but you integrate other people's work often, usually with fetch + merge (or pull).

## Commands

### `git clone <url-or-path> [<dir>]`

Copies a whole repository (all commits and branches) into a new directory, checks out the default branch and saves the source as the remote called `origin`.

Variants: –

```bash
git clone fake-remote-repository local-repo
```

### `git add <file>` / `git commit`

`git add` stages a change; `git commit` saves the staged changes as a new commit on the current branch. `-a` stages all modified tracked files for you.

```bash
git commit -m "<msg>"
git commit -am "<msg>"
```

### `git status`

Besides showing changed files, it compares your branch with its upstream (`origin/master`) as last known locally: "ahead by N", "behind by N", "diverged" or "up to date". It does **not** contact the remote.

Variants: –

### `git push`

Uploads your new commits to the remote and moves the remote branch. It is **rejected** if the remote branch has commits you don't have, because that would not be a fast-forward.

Variants: `-u` sets upstream

```bash
git push origin master
```

### `git fetch`

Downloads new commits from the remote and updates the remote-tracking branches (`origin/master`). It does **not** touch your local branches or working directory.

```bash
git fetch origin
```

### `git merge origin/master`

Merges the fetched remote branch into your current branch. Here both sides have new commits, so git creates a merge commit.

Variants: `--no-edit`

### `git pull`

Shortcut for `git fetch` followed by `git merge` (or `git rebase` with `--rebase`).

```bash
git pull --rebase
```

### `git log --oneline --graph --all`

Shows local and remote-tracking branches together, so you can see how `master` and `origin/master` relate.

Variants: –

### `git remote -v`

Lists the remotes and their URLs. After cloning you see `origin` pointing at `fake-remote-repository`.

Variants: –

## Real-world use

- This is how many small teams and solo projects work: commit on `main`/`master`, `git pull` (fetch + merge) before you push, and push often to keep conflicts small.
- `git pull --rebase` (or `git config --global pull.rebase true`) replays your local commits on top of the remote ones instead of making a merge commit, which keeps history linear.
- Safety: when a push is rejected, never "fix" it with `git push --force`, it would delete your colleague's commits from the remote. Fetch and integrate their work instead. If you really must overwrite, use `git push --force-with-lease`, which refuses when the remote has commits you haven't seen.
