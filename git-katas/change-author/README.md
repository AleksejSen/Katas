# Git Kata: change author

## Setup:

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)


## The task

You finally convinced yourself that you should start with the open source project idea you've cherished for so long.
But alas, you realized after the first few commits that you forgot to setup your username and email.

Your workplace is kind enough to let you use your work computer to contribute to open source projects, but this also means that your new git repo used the global config on your machine, i.e. your work name and email.
On top of all that you've already pushed the first few commits to your remote repository.

No worries, you remember something about [setting up configs](https://git-scm.com/book/en/v2/Customizing-Git-Git-Configuration), [rebasing](https://git-scm.com/book/en/v2/Git-Tools-Rewriting-History).

You also remember that changing the config will only change the `committer` of a commit but not its `author`, so you'll also need to [set](https://git-scm.com/docs/git-commit#Documentation/git-commit.txt---authorltauthorgt) or [reset](https://git-scm.com/docs/git-commit#Documentation/git-commit.txt---reset-author) the author.
You know that you need to rebase all the way from the the [root commit](https://git-scm.com/docs/git-rebase#Documentation/git-rebase.txt---root).

Thankfully you just started the project so you can still [force push](https://git-scm.com/docs/git-push#Documentation/git-push.txt--f) without fear of messing up ([The Perils of Rebasing](https://git-scm.com/book/en/v2/Git-Branching-Rebasing)) someone elses local repo.

## Useful commands
- `git config --local user.name "my name"`
- `git config --local user.email "myemail@home.com"`
- `git rebase -i --root`
- `git commit --amend --author="my name <myemail@home.com>" --no-edit`
- `git commit --amend --reset-author --no-edit`
- `git rebase --continue`
- `git push --force`

## Commands explained

| Command | Useful variants | What it does |
| --- | --- | --- |
| `git config` | `--local`, `--global`, `--list --show-origin` | Reads or sets configuration. `--local` writes to this repository's `.git/config` and overrides `--global` (your user-wide config). The setup script set a *local* work identity, so you must override it locally too. Example: `git config --local user.name "my name"` |
| `git log` with a format | `--format='%h %an <%ae> / %cn <%ce> %s'` | Shows author (`%an`/`%ae`) and committer (`%cn`/`%ce`) separately so you can check both. `git log --pretty=full` works too. |
| `git rebase -i --root` | `-i`, `--root`, `--exec "<cmd>"` | Rewrites every commit starting from the very first (root) commit. In the editor, change `pick` to `edit` (or `e`) on the commits you want to stop at. `--exec` runs a command after each commit is replayed, without needing the editor. |
| `git commit --amend` | `--author="Name <email>"`, `--reset-author`, `--no-edit` | Replaces the latest commit with a new one. `--author` sets an explicit author. `--reset-author` sets the author to your current `user.name`/`user.email` (and resets the author date). `--no-edit` keeps the message. The committer is always taken from your current config. |
| `git rebase --continue` | `--abort` | Continues to the next commit after you stop at an `edit`. `--abort` cancels the whole rebase and restores the original branch. |
| `git push --force` | `--force-with-lease` | Overwrites the remote branch with your rewritten history. `--force-with-lease` is safer because it refuses if the remote has commits you have not seen. Example: `git push --force-with-lease` |
| `git status` | | After the rewrite it says your branch and `origin/master` "have diverged", because every commit now has a new hash. |

## Concepts

- **Author vs committer.** The *author* is who originally wrote the change. The *committer* is who last created or rewrote the commit object. Amending or rebasing updates the committer automatically, but keeps the author unless you use `--author` or `--reset-author`.
- **Config levels.** Git reads system, then global (`~/.gitconfig`), then local (`.git/config`) settings, and the most specific one wins. Setting your identity locally lets you use a different name or email per repository.
- **Commits are immutable.** "Changing" a commit really creates a new commit with a new hash. Because each commit points at its parent, rewriting the root commit gives every later commit a new hash too.
- **`--root`.** Normally rebase needs a base commit to replay onto. `--root` lets you include the very first commit, which has no parent.
- **Rewriting published history.** After the rewrite, your local branch and `origin/master` share no commits, so a normal push is rejected and you need a force push.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

1. Inspect the current authors and committers.

   ```bash
   git log --format='%h %an <%ae> | %cn <%ce> %s'
   ```

   All three commits are by `git-katas working bot <git-katas@workplace.com>`.

2. Set your own identity for this repository only.

   ```bash
   git config --local user.name "my name"
   git config --local user.email "myemail@home.com"
   ```

3. Rewrite every commit from the root, stopping at each one.

   ```bash
   git rebase -i --root
   ```

   In the editor, change `pick` to `edit` on all three lines, then save and close. Git stops at the first commit.

4. At each stop, reset the author and continue (repeat 3 times).

   ```bash
   git commit --amend --reset-author --no-edit
   git rebase --continue
   ```

   Or use an explicit author: `git commit --amend --author="my name <myemail@home.com>" --no-edit`. After the third `--continue` you will see `Successfully rebased and updated refs/heads/master`.

   Shortcut that does steps 3 and 4 in one command without the editor:

   ```bash
   git rebase --root --exec "git commit --amend --reset-author --no-edit"
   ```

5. Verify, then publish the rewritten history.

   ```bash
   git log --format='%h %an <%ae> | %cn <%ce> %s'   # your name everywhere, new hashes
   git status                                        # branch and origin/master have diverged
   git push --force-with-lease                       # or: git push --force
   git log --oneline --all                           # origin/master now matches master
   ```

</details>

## Real-world use

- Fixing a wrong name or email (for example a work email in a personal project) before, or very soon after, publishing a repository.
- For just the last commit, `git commit --amend --reset-author --no-edit` is enough. No rebase is needed.
- Safety tip: only force-push rewritten history on branches nobody else has pulled. Prefer `--force-with-lease` over `--force`. Set `user.name`/`user.email` (locally or with `includeIf` in your global config) **before** you start committing.
