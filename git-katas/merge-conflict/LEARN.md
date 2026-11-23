# Learn: Merge Conflict

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Add/add conflict:** in this kata `file.txt` did not exist in the common ancestor; it was *created* on both `master` and `merge-conflict-branch1` with different content. `git status` reports this as "both added".
- **Conflict markers:** git writes both versions into `file.txt`:

  ```text
  <<<<<<< HEAD
  This is an indispensable truth!
  =======
  This is a relevant fact
  >>>>>>> merge-conflict-branch1
  ```

  `HEAD` is the branch you are on (`master`), the bottom part is the branch you are merging in.
- **Resolving:** edit the file to the content you actually want (here: both lines), remove the markers, then `git add` it. Staging is how you tell git "this conflict is resolved".
- **Merge commit:** because `master` and the branch have diverged, the merge creates a new commit with two parents; neither branch's commits are rewritten.
- Files that changed on only one side (like `greeting.txt`, which is the same on both) are merged automatically; git only stops for the parts it cannot decide on.

## Commands

### `git merge <branch>`

Brings the commits from `<branch>` into the current branch. If the same part of a file changed on both sides, git stops with a conflict and leaves the merge in progress.

```bash
git merge --abort
git merge --continue
git merge merge-conflict-branch1
```

### `git status`

Shows which files are conflicted ("both added" / "both modified") and tells you how to continue or abort the merge.

```bash
git status -s
```

### `git diff`

During a conflict, shows the conflicting parts with both versions.

### `git add <file>`

Marks a conflicted file as resolved by staging your edited version.

```bash
git add file.txt
```

### `git commit`

Concludes the merge by creating a merge commit (two parents). Git suggests the message `Merge branch 'merge-conflict-branch1'`; `--no-edit` accepts it without opening an editor.

```bash
git commit --no-edit
```

### `git log --oneline --graph`

Shows the history as a compact graph. After the merge you see two lines of history joined by the merge commit.

Variants: `--all`

## Real-world use

- This is exactly what happens when two people create or edit the same file on separate branches; you will resolve conflicts like this when merging pull requests or updating your branch with the latest `main`.
- Stuck or made a mess? `git merge --abort` returns to the state before you started the merge.
- Before committing a resolution, search for leftover markers (`git diff --check` warns about them) so you never commit `<<<<<<<` lines.
