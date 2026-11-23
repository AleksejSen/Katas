# Learn: Amending commits

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Commits are immutable.** `--amend` does not change the old commit. It creates a **new commit with a new hash** and moves the branch (`master`) to it. Anything that pointed at the old hash (a tag, a remote branch, a colleague's clone) still points at the old commit.
- **Three trees.** The working directory holds your files, the staging area (index) holds what the next commit will contain, and HEAD is the last commit. `git commit --amend` builds the replacement commit from the index, so stage the change you forgot first.
- **Amend only touches the tip.** It only rewrites the most recent commit. To change older commits, use `git rebase -i` (see the squashing and reorder-the-history katas).
- **Amending with nothing staged** still rewrites the commit, which is a handy way to fix only the message. The commit normally gets a new hash because the committer timestamp changes. Within the same second, the hash can come out identical.
- **The reflog is your safety net.** `git reflog` shows `commit (initial)` followed by one `commit (amend)` entry for each amend, so you can always go back with `git reset --hard <old-hash>`.

## Commands

### `git status`

Shows which files are untracked, modified, or staged. It only reads the repository and changes nothing. Example: after setup, `bar.txt` is listed as untracked (`?? bar.txt`).

```bash
git status -s   # short format
```

### `git add <file>`

Copies the current content of a file from the working directory into the staging area (index), so it is included in the next commit.

```bash
git add bar.txt
git add .
```

### `git log`

Lists the commits reachable from HEAD. `-p` also prints the diff that each commit introduced, and `--stat` prints only the names of the changed files.

Variants: `--oneline`, `--graph`, `-p` / `--patch`, `--stat`

```bash
git log -p
```

### `git show [<commit>]`

Shows one commit (HEAD by default): its metadata, message and diff.

```bash
git show
git show HEAD
git show --stat
```

### `git commit --amend`

Replaces the last commit with a new one. The new commit is made from the current staging area, has the same parent, and starts with the old message so you can edit it. The old commit is not deleted, but no branch points to it any more (you can still find it with `git reflog`).

Variants: `--no-edit` (keep the message), `-m "new message"`

```bash
git add bar.txt && git commit --amend --no-edit
```

### `git reflog`

Lists every position HEAD has pointed to. Use it to find the commit as it was before you amended it.

```bash
git reflog show HEAD
```

## Real-world use

- You just committed and noticed a forgotten file, a typo, or a bad commit message: stage the fix and run `git commit --amend` (add `--no-edit` to keep the message).
- During code review, people often amend their latest commit and then update the pull request with `git push --force-with-lease`.
- **Safety:** do not amend a commit that you have already pushed to a shared branch. Other people have the old hash, so their history and yours will diverge. If you must update a pushed commit, use `git push --force-with-lease` rather than `--force`, and only on branches that you own.
