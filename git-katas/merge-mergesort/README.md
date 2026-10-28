# Git Kata: Merge Mergesort
In this kata you will be facing your first merge conflict!
There will be two different branches:

* Mergesort-Impl
* master

The task is to look at the merge conflict, and solve it by editing the file accordingly.

## Setup:

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task

1. Run `git branch` to see the two branches present
2. Merge `Mergesort-Impl` into `master`
3. Either:
   1. Solve the merge conflict with your favorite editor and finish the merge (`git status` will tell you what to do), **or**
   2. Use `git mergetool --tool=emerge` (for emacs fans) or `git mergetool --tool=vimdiff` (for vim fans) and finish the merge (`git status` will tell you what to do)

## Relevant commands
- `git branch`
- `git merge`
- `git status`
- `git mergetool --tool=emerge`
- `git mergetool --tool=vimdiff`
- `git add`
- `git commit`


## Commands explained

| Command | Useful variants | What it does |
| --- | --- | --- |
| `git branch` | `git branch -v`, `git branch -a` | Lists local branches; the one marked `*` is where `HEAD` currently points. `-v` also shows the latest commit on each branch. Example: `git branch -v` |
| `git merge <branch>` | `git merge --abort`, `git merge --no-ff <branch>` | Combines the history of `<branch>` into the current branch. If both branches changed the same lines, git stops with a *conflict*, writes conflict markers into the file and leaves the merge "in progress". `--abort` cancels the merge and restores the pre-merge state. Example: `git merge Mergesort-Impl` |
| `git status` | `git status -s` | Shows the current branch, staged / unstaged / untracked files and, during a merge, which files are "both modified" (conflicted) and how to continue. |
| `git diff` | `git diff --merge`, `git diff --ours/--theirs` | During a conflict, `git diff` shows the conflicting hunks in a combined format, so you can see what each side changed. |
| `git mergetool --tool=<tool>` | `--tool=vimdiff`, `--tool=emerge`, `--tool=meld` | Opens each conflicted file in a visual merge tool. When you save and quit, git marks the file as resolved (stages it). It may leave a `mergesort.py.orig` backup file behind. |
| `git add <file>` | `git add mergesort.py` | After you edited a conflicted file, `git add` marks it as **resolved** by putting the final version into the staging area. |
| `git commit` | `git commit --no-edit`, `git merge --continue` | Finishes the merge by creating a *merge commit* with two parents. Git pre-fills the message `Merge branch 'Mergesort-Impl'`. `git merge --continue` does the same thing. |
| `git log --oneline --graph --all` | | Draws the commit graph, so you can see the two branches and the merge commit joining them. |

## Concepts

- **Diverged branches:** both `master` and `Mergesort-Impl` have a commit the other does not have, starting from the shared "Fake it till you make it" commit. Git therefore cannot simply fast-forward and must do a *three-way merge* (common ancestor + your side + their side).
- **Merge conflict:** when both sides changed the same lines differently, git cannot decide which is right. It inserts markers into the file: everything between `<<<<<<< HEAD` and `=======` is your current branch (`master`), everything between `=======` and `>>>>>>> Mergesort-Impl` is the branch being merged in.
- **Resolving means editing:** you choose one side, the other, or a combination, delete all marker lines, then `git add` the file. Git does not check that the code works, only that you said "resolved".
- **Merge commit:** a commit with two parents. It records that the two lines of history were joined, and the history of both branches is kept intact.
- In this kata the two implementations are logically the same but differ in naming (`last` vs `fourth`) and line order, which is a realistic source of conflicts. Whatever you pick, make it consistent (don't keep `last` in one line and `fourth` in another).

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

1. Look at the branches and the history:

   ```bash
   git branch
   git log --oneline --graph --all
   ```

   You should see `master` (marked with `*`) and `Mergesort-Impl`, each with one commit on top of the shared "Fake it till you make it" commit.

2. Merge the feature branch into `master`:

   ```bash
   git merge Mergesort-Impl
   ```

   Git reports `CONFLICT (content): Merge conflict in mergesort.py` and `Automatic merge failed`.

3. Inspect the state:

   ```bash
   git status
   git diff
   ```

   `mergesort.py` is listed under "Unmerged paths" as "both modified". The file contains several conflict blocks: the order of the `left`/`right` lines in `merge_sort2`, and `last` vs `fourth` in `merge_sort4`.

4. Resolve the conflict, either:

   - **Manually:** open `mergesort.py` in an editor, keep one consistent version of each block and delete every `<<<<<<<`, `=======` and `>>>>>>>` line. For example keep the `fourth` naming everywhere in `merge_sort4`.
   - **With a merge tool:**

     ```bash
     git mergetool --tool=vimdiff
     ```

5. Mark the file as resolved and check there are no markers left:

   ```bash
   grep -n '<<<<<<<\|>>>>>>>\|=======' mergesort.py   # should print nothing
   git add mergesort.py
   git status
   ```

   `git status` now says "All conflicts fixed but you are still merging".

6. Finish the merge:

   ```bash
   git commit --no-edit     # or: git merge --continue
   ```

7. Look at the result:

   ```bash
   git log --oneline --graph --all
   ```

   You should see the two branches joining in a merge commit `Merge branch 'Mergesort-Impl'`. If you used a merge tool, you may also have an untracked `mergesort.py.orig` backup you can delete.

</details>

## Real-world use

- Conflicts happen constantly when several people edit the same file, for example when you merge `main` into your feature branch or merge a pull request.
- If you get lost in the middle of a conflict, `git merge --abort` brings you back to the state before the merge, so you can start again.
- Always run your tests (or at least read the result) after resolving: a conflict-free file can still be broken code.
