# Git Kata: Rebase Multiple

## Setup:

Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## Tasks

In this exercise, we will see how `merge` and `rebase` differ when our branches (`incremental-change-[merge/rebase]`) has multiple commits ahead of the base branch (`master`).

1. Check out how the tree looks using `git log --oneline --graph --all`.
2. Switch to branch `incremental-change-merge`.
3. Use `git diff` to see the differences.
4. Use `git merge` to incorporate new changes from `master` to `incremental-change-merge`.
5. Resolve the conflicts and *continue* merge operation.
6. See how the tree looks like now?
7. Switch to branch `incremental-change-rebase`. This branch is basically an initial copy of `incremental-change-merge`.
8. Use `git rebase` to incorporate new changes from `master` to `incremental-change-rebase`.
9. Resolve the conflicts (multiple times).
10. See how the tree looks like now?

## Relevant commands
- `git log --oneline --graph --all`
- `git diff`
- `git merge`
- `git rebase`
- `git status`

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

1. Set up and look at the graph.

    ```bash
    source setup.sh
    git log --oneline --graph --all
    ```

    You see `add greetings` at the bottom. One line goes to `master change` (`master`), the other line has `change 1`, `change 2`, `change 3` (both `incremental-change-merge` and `incremental-change-rebase` point at `change 3`).

2. Switch to the merge branch and compare it with `master`.

    ```bash
    git switch incremental-change-merge
    git diff master
    ```

    All three files `greeting1.txt`, `greeting2.txt` and `greeting3.txt` differ. Both branches changed the same lines, so conflicts are coming.

3. Merge `master` into the branch.

    ```bash
    git merge master
    git status
    ```

    You get `CONFLICT (content)` for **all three** files at once, and `git status` lists them as `both modified`.

4. Resolve the conflicts. Open each file and choose the final text, e.g. `greeting1.txt`:

    ```text
    <<<<<<< HEAD
    hello random people
    =======
    hellooooo
    >>>>>>> master
    ```

    Replace the whole block with what you want (for example `hello random people`), and do the same for `greeting2.txt` and `greeting3.txt`. Then:

    ```bash
    git add greeting1.txt greeting2.txt greeting3.txt
    git merge --continue        # or: git commit
    ```

    An editor opens with the message `Merge branch 'master' into incremental-change-merge`. Save and close it.

5. Look at the tree.

    ```bash
    git log --oneline --graph --all
    ```

    There is a new merge commit on `incremental-change-merge` with two parents: `change 3` and `master change`. The original three commits are unchanged.

6. Switch to the rebase branch and rebase it onto `master`.

    ```bash
    git switch incremental-change-rebase
    git rebase master
    ```

    The rebase stops at the first commit: `could not apply ... change 1`, with a conflict in `greeting1.txt`. Here `HEAD` (`<<<<<<< HEAD`) is the `master` version (`hellooooo`) and the other side is your commit (`hello random people`).

7. Resolve and continue, once per commit.

    ```bash
    # edit greeting1.txt, remove the markers
    git add greeting1.txt
    git rebase --continue       # an editor may open for the commit message: save and close
    ```

    It now stops at `change 2` with a conflict in `greeting2.txt`. Resolve it, `git add greeting2.txt`, `git rebase --continue`. Then the same for `change 3` and `greeting3.txt`. At the end you see `Successfully rebased and updated refs/heads/incremental-change-rebase.`

8. Compare the result.

    ```bash
    git log --oneline --graph --all
    ```

    `incremental-change-rebase` is now a straight line: `add greetings` → `master change` → `change 1` → `change 2` → `change 3`. The three commits have new shas and there is no merge commit. `incremental-change-merge` still shows the fork and merge.

</details>

