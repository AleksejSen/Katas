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

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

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

