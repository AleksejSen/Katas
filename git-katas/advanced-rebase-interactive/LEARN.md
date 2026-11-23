# Learn: advanced-rebase-interactive

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **The todo list is a script.** It runs top to bottom, oldest commit first, starting from `v0.0`. Each line produces a new commit, and moving lines around reorders history.
- **squash vs fixup.** Both combine a commit into the line above it. `squash` lets you edit the combined message, while `fixup` keeps only the message of the earlier commit. Use `fixup` for "oops" commits like `I forgot a semicolon`.
- **Splitting a commit.** Mark it `edit`. When the rebase stops, `git reset HEAD^` turns its changes back into uncommitted files. Make several smaller commits, then run `git rebase --continue`. This is how you separate `other.code` from the Hello World work.
- **Dropping commits removes them from the branch, not from the object store.** After you drop `important secret`, the file is gone from `master`'s history. The old commits remain reachable through the reflog until they are garbage-collected, and anyone who already fetched them still has them.
- **Rebasing changes hashes.** Every rewritten commit gets a new hash. `v0.0` and `origin/master` stay where they are, which makes them good, stable bases.

## Commands

### Inspecting the repo

### `ls -l`, `tail -n +1 *`

Shell commands, not git. They list the files and print every file with a `==> name <==` header so you can see the current content.

### `git log --oneline`

Prints a compact history, newest first. Use it to see the tag `v0.0` and the ten feature commits.

Variants: `--decorate`, `--graph`

### `git log --stat`

Shows which files each commit changed. Use it to find the commit that added `private.secret` and the one that also added `other.code`.

### `git log --patch` (`-p`)

Shows the full diff of each commit. You can limit it to one file with `-- <path>`.

```bash
git log -p -- hello.code
```

### `git show <commit>`

Shows a single commit and its diff.

```bash
git show HEAD~3
```

### Running the rebase

### `git rebase -i <ref>`

Opens the todo list ("recipe") of all commits after `<ref>`, oldest first. Change the word in front of each line to tell git what to do, then save and close the editor. Git rebuilds the history and moves `master` to the result.

```bash
git rebase --interactive v0.0
```

### Todo list commands

### `pick` (`p`)

Keep the commit as it is.

### `reword` (`r`)

Keep the changes, but open the editor so you can change the message.

### `squash` (`s`)

Melt this commit into the commit above it and open the editor with both messages so you can combine them.

### `fixup` (`f`)

Like `squash`, but silently discards this commit's message.

Variants: `fixup -C` (keep this commit's message instead)

### `drop` (`d`)

Remove the commit from the history completely.

Variants: or delete the line

### `edit` (`e`)

Apply the commit and then pause the rebase so you can amend or split it, for example with `git reset HEAD^` followed by several commits.

### Controlling and recovering

### `git rebase --continue` / `--abort`

`--continue` resumes after an `edit` stop or a resolved conflict. `--abort` restores the branch exactly as it was before the rebase.

### `git reset HEAD^`

During an `edit` stop, this moves HEAD back one commit and keeps that commit's changes as unstaged files, so you can commit them again in smaller pieces.

Variants: (mixed reset, which is the default)

### `git reflog` / `git reset --hard ORIG_HEAD`

Find the history from before the rebase, and jump back to it if you made a mess.

## Real-world use

- Before you open a pull request, clean up your "WIP", "fix typo" and "debugging" commits so that reviewers see a small number of logical commits, each with a clear message.
- Split commits that mix unrelated changes, so that each one can be reviewed, reverted or cherry-picked on its own.
- **Safety:**
  - Only rewrite commits that have not been pushed to a shared branch. On your own feature branch, update the remote with `git push --force-with-lease`.
  - If a secret was **ever pushed**, rewriting history is not enough. Revoke or rotate the secret, because other people (and the server) may already have it.
