# Learn: Squash commits

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Squashing** turns several commits into one. The resulting commit contains the combined changes of all of them. Its parent is the parent of the first squashed commit (`initial file`).
- **Todo order is oldest first.** The commit you squash *into* must be the first `pick` line, and every `squash` or `fixup` line is melted into the commit above it.
- **Amending the tip.** After squashing, the feature commit is the latest commit, so you can change its contents with `git add` followed by `git commit --amend`, and the history stays at two commits.
- **Literal `\n`.** The setup used `echo "text\n"`. Bash's `echo` does not interpret escape sequences without `-e`, so the file contains the two characters backslash and `n`. That is why they show up as visible "ugly" text in `file.txt`.
- **New history, new hashes.** The squashed commit is new. The old five commits are only reachable through `git reflog` (or `ORIG_HEAD`) until they are garbage-collected.

## Commands

### `git log`

Shows the history, newest first. `-p` shows the diffs, so you can see the literal `\n` text being added in each commit.

Variants: `--oneline`, `-p`, `--stat`

### `git rebase -i <ref>`

Opens a todo list of every commit after `<ref>`, oldest first. Keep the first line as `pick` and change the others to `squash` (`s`) or `fixup` (`f`), and git combines them into one commit. `HEAD~5` means "five commits before HEAD", which here is the `initial file` commit.

```bash
git rebase -i HEAD~5
git rebase -i <hash-of-initial-file>
```

### todo command `squash` / `fixup`

`squash` melts a commit into the one above it and opens the editor with all the messages so you can write one good message. `fixup` does the same but discards that commit's message.

### `git add <file>`

Stages your cleaned-up `file.txt`.

### `git commit --amend`

Replaces the latest commit with one built from the current staging area. This lets you fold the `\n` cleanup into the squashed commit **without adding a new commit**.

Variants: `--no-edit`, `-m "msg"`

### `git rebase --continue` / `--abort`

Resume or cancel a rebase that stopped.

### `git reset --hard ORIG_HEAD` / `git reflog`

Get back to the history from before the rebase if you want to start over.

## Real-world use

- Before merging a feature branch, squash your "wip", "more" and "fix" commits into one or a few meaningful commits. Many teams also use "Squash and merge" on GitHub or GitLab.
- Use `git commit --amend` to make last-minute fixes to the commit you just squashed.
- **Safety:** squashing rewrites history, so never squash commits that others have already pulled. As the file itself says, *NEVER change public history*. On your own pushed feature branch, update it with `git push --force-with-lease`.
