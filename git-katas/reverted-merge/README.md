# Git Kata: Reverted merge

In this kata, we explore the problems of reverting a merge commit.

## The story

Your team uses this amazing library-1.2.3 for its development, which is
maintained by another team.

At some point, your team integrates a new version library-1.2.4. Because you are
prudent, you do this on a branch `integrate-library-1.2.4`.

Unfortunately, you discover after your merge that the library has a bug, which
has to be fixed by this other team. To prevent the bug from being released into
production, you decide to revert the merge commit.

## Setup

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task

1. Revert the merge commit. To resolve the conflict, you need to determine what
features should be included in `mymodule.txt`.
   * You can tell whether feature X should be included or not by when it was
     commited.
   * You may assume that feature Y is also working with the old library version.
2. Take the role of the library team and fix the bug in the library on the
   integrate branch, e.g. change `lib.txt`.
3. Next we explore how you can get the changes from the branch into the master
   again. First try to merge to see what happens. The `lib.txt` file changes as
   expected, but '`mymodule.txt` does not. For an in depth discussion of
   the reason why, consult this gist: [Reverting a faulty merge](https://github.com/git/git/blob/master/Documentation/howto/revert-a-faulty-merge.txt).

> reverting a merge commit also
> undoes the _data_ that the commit changed, but it does absolutely
> nothing to the effects on _history_ that the merge had.
>
> So the merge will still exist, and it will still be seen as joining
> the two branches together, and future merges will see that merge as
> the last shared state

4. Undo the merge with a reset --hard
5. Revert the revert and try the merge again. This time it works.

## Useful commands

* `git revert -m 1 <merge-sha1>`
* `git log --oneline --graph --all`
* `git add <file-name>`
* `git revert --continue`
* `git switch <branch-name>`
* `git merge <branch-name>`
* `git reset --hard <sha1>`
* `git revert <sha1>`

## Commands explained

| Command | Important flags / variants | What it does |
| --- | --- | --- |
| `git log --oneline --graph --all` | – | Draws the commit graph so you can find the merge commit and its sha. |
| `git revert <sha>` | `--no-edit` | Creates a **new** commit that undoes the changes of `<sha>`. History is not rewritten, so it is safe on shared branches. Example: `git revert 1a2b3c4`. |
| `git revert -m 1 <merge-sha>` | `-m <parent-number>` / `--mainline` | A merge commit has two parents, so git needs to know which side is the "main line". `-m 1` means: keep the first parent (the branch you were on when merging, here `master`) and undo what the merge brought in from the other branch. |
| `git revert --continue` | `--abort`, `--skip` | After a revert stops on a conflict, resolve the files, `git add` them, and run `--continue` to create the revert commit. `--abort` cancels the revert. |
| `git add <file>` | – | Marks a conflicted file as resolved (stages its content). |
| `git switch <branch>` | older: `git checkout <branch>` | Moves `HEAD` to the branch and updates the working directory. |
| `git commit -am "<msg>"` | `-a` stages all modified tracked files | Creates a new commit. Used here to "fix the library" on the integrate branch. |
| `git merge <branch>` | `--abort` | Merges `<branch>` into the current branch. It only brings in commits that are **not already** part of the current branch's history. |
| `git reset --hard <sha>` | `HEAD~1`, `ORIG_HEAD` | Moves the current branch to `<sha>` and makes the staging area and working directory match it. Uncommitted changes are lost. Example: `git reset --hard HEAD~1` removes the last commit from the branch. |
| `git show <sha>` | `--stat` | Shows a commit's message and the changes it made. |

## Concepts

- **Revert adds, it does not remove.** `git revert` writes a new commit with the opposite changes. The original commit stays in history.
- **Merge commits have parents.** The merge commit `Merge integrate-library-1.2.4` has parent 1 = `Add feature X` (`master`) and parent 2 = `Use new functionality in mymodule` (the integrate branch). `-m 1` tells revert to go back to the parent 1 content.
- **Reverting a merge undoes the data, not the history.** After the revert, the files look like before the merge, but git still knows that the integrate commits were merged. A later `git merge` computes the merge base and only takes commits that are new since then (here only the bug fix). The old changes, like `module using library-1.2.4`, are **not** brought back.
- **Revert the revert.** To get the old changes back, you revert the revert commit. That re-applies the original merge's changes. After that, merging the branch again brings in the new fix.
- **Merge base.** The merge base is the newest commit that both branches share. Git compares both tips with it to decide what changed. After the first merge, the merge base moves to the tip of the integrate branch at that time.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

1. Set up and inspect the history.

    ```bash
    source setup.sh
    git log --oneline --graph --all
    cat lib.txt mymodule.txt
    ```

    `master` has: `Adding module with its library` → `Add feature X` → `Merge integrate-library-1.2.4` → `Add feature Y`. The branch `integrate-library-1.2.4` has `Update to library version 1.2.4` and `Use new functionality in mymodule`.

2. Revert the merge commit. It is the parent of `HEAD` (`HEAD~1`); you can also copy its sha from the log.

    ```bash
    git revert -m 1 HEAD~1
    ```

    You get a conflict in `mymodule.txt`, because `Add feature Y` added a line right next to a line the revert wants to remove. `lib.txt` is reverted to `library-1.2.3` without a conflict.

3. Resolve `mymodule.txt`. Remove everything that came with the new library: the `1.2.4` reference and `Use new library functionality`. Keep feature X (committed before the merge, so it works with 1.2.3) and feature Y (you may assume it works with the old library). The file should be:

    ```text
    module using library-1.2.3
    Promising feature X
    Useful feature Y
    ```

    Then:

    ```bash
    git add mymodule.txt
    git revert --continue       # save and close the editor
    git log --oneline --graph --all
    ```

    There is now a `Revert "Merge integrate-library-1.2.4"` commit on top of `master`.

4. Act as the library team: fix the bug on the integrate branch.

    ```bash
    git switch integrate-library-1.2.4
    echo "Bug fixed" >> lib.txt
    git commit -am "Fix bug in library"
    git switch master
    ```

5. Try to merge the fixed branch.

    ```bash
    git merge integrate-library-1.2.4
    ```

    Git only sees **one** new commit (`Fix bug in library`). Depending on how you changed `lib.txt` you may get a conflict in `lib.txt`. If so, take the branch version and finish the merge:

    ```bash
    git checkout --theirs lib.txt     # or: git restore --theirs lib.txt
    git add lib.txt
    git commit --no-edit
    cat mymodule.txt
    ```

    `mymodule.txt` still says `module using library-1.2.3` and does not have `Use new library functionality`. Those changes are already "merged" in git's eyes, and the revert removed them.

6. Undo this merge.

    ```bash
    git reset --hard HEAD~1
    git log --oneline -3
    ```

    `master` is back at the `Revert "Merge integrate-library-1.2.4"` commit.

7. Revert the revert, then merge again.

    ```bash
    git revert --no-edit HEAD      # HEAD is the revert commit
    cat lib.txt mymodule.txt       # 1.2.4 content is back
    git merge integrate-library-1.2.4
    cat lib.txt mymodule.txt
    git log --oneline --graph --all
    ```

    The revert of the revert is called `Revert "Revert ..."` (or `Reapply ...` in newer git). The merge now goes through without conflict: `lib.txt` has `library-1.2.4`, `New library functionality` and your bug fix, and `mymodule.txt` again uses library 1.2.4, with feature X and Y.

</details>

## Real-world use

- Use `git revert` (and `git revert -m 1` for merges) to undo something that is already on a shared branch such as `main`. It is safe because it does not rewrite history.
- Remember: when you want to re-merge a branch whose merge was reverted, first **revert the revert**, otherwise part of the branch's changes stays missing without any warning.
- Safety: `git reset --hard` throws away commits and uncommitted changes, and rewrites the branch. Use it only on local, not-yet-pushed work. If you reset by mistake, `git reflog` shows where the branch was before.
