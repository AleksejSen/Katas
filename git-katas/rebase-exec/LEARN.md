# Learn: Rebase Exec

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Rebase replays commits.** `git rebase` takes a list of commits, and re-applies them one at a time on top of a base. Each re-applied commit is a *new* commit with a new sha, even if its content is unchanged.
- **The todo list.** Interactive rebase (`-i`) shows a plan in your editor. Every line is an instruction (`pick <sha> <msg>`, `exec <command>`, ...). `--exec` simply adds `exec` lines for you.
- **Exit codes drive the rebase.** A script that exits `0` means success; any non-zero exit code makes the rebase pause. This is how you can check that *every* commit builds and passes tests, not just the last one.
- **Stopping mid-rebase.** When the rebase stops, `HEAD` points at the commit that was just replayed (it is a detached `HEAD`, not on `master`). Anything you do now, such as `git commit --amend`, changes that point in history.
- **Amending rewrites a commit.** `git commit --amend` creates a replacement commit. Because the rebase continues on top of it, all later commits are rewritten too.

## Commands

### `./test.sh`

Runs the kata's "test suite". It prints the short sha of `HEAD` and exits with `0` (pass) or `1` (fail). Git only cares about the exit code.

Variants: –

### `git log`

Shows the commit history. `-p` also shows the patch (diff) each commit introduced, e.g. `git log -p -- test.sh` shows every change to `test.sh`.

Variants: `--oneline`, `--graph`, `-p`

### `git tag`

Creates a fixed, human-readable name for a commit. Setup created `initial-commit`, so you can write `initial-commit` instead of a sha.

```bash
git tag <name> [<commit>]
```

### `git rebase -i <upstream>`

Replays every commit after `<upstream>` one by one, following a "todo list" you can edit (`pick`, `reword`, `edit`, `squash`, `fixup`, `drop`, `exec`). Rewrites history: replayed commits get new shas.

Variants: `-i` / `--interactive`

### `git rebase --exec <cmd>`

Inserts an `exec <cmd>` line after every `pick` in the todo list. If the command exits non-zero, the rebase **stops** right after that commit so you can fix it.

Variants: `-x <cmd>`, combine with `-i`

```bash
git rebase -i --exec ./test.sh initial-commit
```

### `git add`

Stages the current content of a file (copies it from the working directory into the staging area/index).

```bash
git add <file>
```

### `git commit --amend`

Replaces the current `HEAD` commit with a new one containing what is staged. The old commit is not modified, a new commit (new sha) takes its place.

Variants: `--no-edit` keeps the message

### `git rebase --continue`

Resumes a stopped rebase and continues with the rest of the todo list.

Variants: –

### `git rebase --abort`

Gives up and puts the branch back exactly where it was before the rebase started.

Variants: –

### `git status`

During a rebase it shows "interactive rebase in progress", the last commands done and the next ones to run.

Variants: –

## Real-world use

- Before you open a pull request, run `git rebase -i --exec "make test" origin/master` (or your project's test command) to check that every commit builds and passes tests. That makes `git bisect` and reverting single commits much easier later.
- `--exec` works with any command, for example a linter or formatter: `git rebase -x "npm run lint" main`.
- Safety: rebasing and amending rewrite history. Only do it on commits that you have not shared yet. If you must update a branch you already pushed, use `git push --force-with-lease`, never plain `--force`. If something goes wrong, `git rebase --abort` (during the rebase) or `git reflog` (afterwards) gets you back.
