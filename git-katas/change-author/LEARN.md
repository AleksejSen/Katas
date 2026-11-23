# Learn: change author

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Author vs committer.** The *author* is who originally wrote the change. The *committer* is who last created or rewrote the commit object. Amending or rebasing updates the committer automatically, but keeps the author unless you use `--author` or `--reset-author`.
- **Config levels.** Git reads system, then global (`~/.gitconfig`), then local (`.git/config`) settings, and the most specific one wins. Setting your identity locally lets you use a different name or email per repository.
- **Commits are immutable.** "Changing" a commit really creates a new commit with a new hash. Because each commit points at its parent, rewriting the root commit gives every later commit a new hash too.
- **`--root`.** Normally rebase needs a base commit to replay onto. `--root` lets you include the very first commit, which has no parent.
- **Rewriting published history.** After the rewrite, your local branch and `origin/master` share no commits, so a normal push is rejected and you need a force push.

## Commands

### `git config`

Reads or sets configuration. `--local` writes to this repository's `.git/config` and overrides `--global` (your user-wide config). The setup script set a *local* work identity, so you must override it locally too.

Variants: `--local`, `--global`, `--list --show-origin`

```bash
git config --local user.name "my name"
```

### `git log` with a format

Shows author (`%an`/`%ae`) and committer (`%cn`/`%ce`) separately so you can check both. `git log --pretty=full` works too.

Variants: `--format='%h %an <%ae> / %cn <%ce> %s'`

### `git rebase -i --root`

Rewrites every commit starting from the very first (root) commit. In the editor, change `pick` to `edit` (or `e`) on the commits you want to stop at. `--exec` runs a command after each commit is replayed, without needing the editor.

Variants: `-i`, `--root`, `--exec "<cmd>"`

### `git commit --amend`

Replaces the latest commit with a new one. `--author` sets an explicit author. `--reset-author` sets the author to your current `user.name`/`user.email` (and resets the author date). `--no-edit` keeps the message. The committer is always taken from your current config.

Variants: `--author="Name <email>"`, `--reset-author`, `--no-edit`

### `git rebase --continue`

Continues to the next commit after you stop at an `edit`. `--abort` cancels the whole rebase and restores the original branch.

Variants: `--abort`

### `git push --force`

Overwrites the remote branch with your rewritten history. `--force-with-lease` is safer because it refuses if the remote has commits you have not seen.

Variants: `--force-with-lease`

```bash
git push --force-with-lease
```

### `git status`

After the rewrite it says your branch and `origin/master` "have diverged", because every commit now has a new hash.

## Real-world use

- Fixing a wrong name or email (for example a work email in a personal project) before, or very soon after, publishing a repository.
- For just the last commit, `git commit --amend --reset-author --no-edit` is enough. No rebase is needed.
- Safety tip: only force-push rewritten history on branches nobody else has pulled. Prefer `--force-with-lease` over `--force`. Set `user.name`/`user.email` (locally or with `includeIf` in your global config) **before** you start committing.
