# Learn: Git katas: Interactive rebase with --autosquash option

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **The fix commit's message carries the instructions.** `--fixup=<id>` copies the target commit's subject after `fixup! `. `--autosquash` matches commits by that subject (or by hash) to know where to move them.
- **fixup vs squash.** `fixup` throws away the fix commit's message, while `squash` lets you edit the combined message. For a typo fix you want `fixup`.
- **Rewriting a commit rewrites everything after it.** Fixing `Add documentation` changes its hash, and therefore the hashes of `Add Unrelated stuff feature` and `Test for feature hello world`. `Hello World feature` and `v0.0` keep theirs.
- **Commits are found by reference.** A hash, `HEAD~2`, or `:/text` (the newest commit whose message matches the text) all work as `<commit id>`.

## Commands

### `ls -l`, `tail -n +1 *`

Shell commands, not git. They list the files and print their contents, which is how you spot `Helo Wrld` in `README.md`.

### `git log --oneline`

Shows the history, newest first. `--stat` shows which files each commit changed, which helps you find the commit that added `README.md`.

Variants: `--stat`, `--patch`, `--decorate`

### `git log -- <file>`

Shows only the commits that touched that file. This is the quickest way to find the commit you need to fix.

```bash
git log --oneline -- README.md
```

### `git show <commit>`

Shows one commit and its diff, so you can confirm it is the one you want to fix.

```bash
git show HEAD~2
```

### `git add <file>`

Stages your corrected `README.md`.

### `git commit --fixup=<commit>`

Creates a normal commit whose message is `fixup! <subject of target>`. The commit itself is ordinary. Its message is a marker that `--autosquash` recognizes later. `--squash` works the same way but uses `squash! `, so you get to edit the combined message.

Variants: `--fixup=:/Add documentation` (the newest commit whose message matches the text), `--squash=<commit>`

### `git rebase -i --autosquash <base>`

Opens the interactive rebase todo list with every `fixup!` or `squash!` commit already moved under its target and marked `fixup` or `squash`. Save and close the editor, and the fix is melted into the original commit.

```bash
git rebase -i --autosquash v0.0
git config rebase.autoSquash true   # or
```

### `git reset --hard ORIG_HEAD`

Undoes the rebase you just finished, if you need to.

## Real-world use

- During code review, a reviewer asks for a change to an earlier commit in your branch. Commit the change with `git commit --fixup=<that commit>`. Just before merging, run `git rebase -i --autosquash <base>` to fold the fixes in.
- Set `git config --global rebase.autoSquash true` so that every `git rebase -i` arranges fixups automatically.
- **Safety:** autosquash rewrites history, so use it on commits that have not been shared yet. If you have already pushed your own feature branch, update it with `git push --force-with-lease`.
