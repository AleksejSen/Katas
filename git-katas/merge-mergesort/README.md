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

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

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

