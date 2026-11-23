# Learn: Merge Mergesort

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Diverged branches:** both `master` and `Mergesort-Impl` have a commit the other does not have, starting from the shared "Fake it till you make it" commit. Git therefore cannot simply fast-forward and must do a *three-way merge* (common ancestor + your side + their side).
- **Merge conflict:** when both sides changed the same lines differently, git cannot decide which is right. It inserts markers into the file: everything between `<<<<<<< HEAD` and `=======` is your current branch (`master`), everything between `=======` and `>>>>>>> Mergesort-Impl` is the branch being merged in.
- **Resolving means editing:** you choose one side, the other, or a combination, delete all marker lines, then `git add` the file. Git does not check that the code works, only that you said "resolved".
- **Merge commit:** a commit with two parents. It records that the two lines of history were joined, and the history of both branches is kept intact.
- In this kata the two implementations are logically the same but differ in naming (`last` vs `fourth`) and line order, which is a realistic source of conflicts. Whatever you pick, make it consistent (don't keep `last` in one line and `fourth` in another).

## Commands

### `git branch`

Lists local branches; the one marked `*` is where `HEAD` currently points. `-v` also shows the latest commit on each branch.

```bash
git branch -v
git branch -a
```

### `git merge <branch>`

Combines the history of `<branch>` into the current branch. If both branches changed the same lines, git stops with a *conflict*, writes conflict markers into the file and leaves the merge "in progress". `--abort` cancels the merge and restores the pre-merge state.

```bash
git merge --abort
git merge --no-ff <branch>
git merge Mergesort-Impl
```

### `git status`

Shows the current branch, staged / unstaged / untracked files and, during a merge, which files are "both modified" (conflicted) and how to continue.

```bash
git status -s
```

### `git diff`

During a conflict, `git diff` shows the conflicting hunks in a combined format, so you can see what each side changed.

```bash
git diff --merge
git diff --ours/--theirs
```

### `git mergetool --tool=<tool>`

Opens each conflicted file in a visual merge tool. When you save and quit, git marks the file as resolved (stages it). It may leave a `mergesort.py.orig` backup file behind.

Variants: `--tool=vimdiff`, `--tool=emerge`, `--tool=meld`

### `git add <file>`

After you edited a conflicted file, `git add` marks it as **resolved** by putting the final version into the staging area.

```bash
git add mergesort.py
```

### `git commit`

Finishes the merge by creating a *merge commit* with two parents. Git pre-fills the message `Merge branch 'Mergesort-Impl'`. `git merge --continue` does the same thing.

```bash
git commit --no-edit
git merge --continue
```

### `git log --oneline --graph --all`

Draws the commit graph, so you can see the two branches and the merge commit joining them.

## Real-world use

- Conflicts happen constantly when several people edit the same file, for example when you merge `main` into your feature branch or merge a pull request.
- If you get lost in the middle of a conflict, `git merge --abort` brings you back to the state before the merge, so you can start again.
- Always run your tests (or at least read the result) after resolving: a conflict-free file can still be broken code.
