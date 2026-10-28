# Git Kata: 3-Way Merge

## Setup

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task

You again live in your own branch, this time we will be doing a bit of juggling with branches, to show how lightweight branches are in git.

1. Create a branch called greeting and switch to it
2. Edit the greeting.txt to contain your favorite greeting
3. Add greeting.txt files to the staging area
4. Commit
5. Switch back to the master branch
6. Create a file README.md with information about this repository
7. Add the README.md file to staging area and make the commit
8. What is the output of `git log --oneline --graph --all`?
9. Diff the branches
10. Merge the greeting branch into master
11. What is the output of `git log --oneline --graph --all` now? Observe the extra merge commit created with the message "Merge branch 'greeting'".

## Useful commands

- `git branch`
- `git branch <branch-name>`
- `git branch -d <branch-name>`
- `git switch <branch-name>`
- `git switch -c <branch-name>`
- `git branch -v`
- `git add`
- `git commit`
- `git commit -m`
- `git merge <branch-name>`
- `git diff <branchA> <branchB>`
- `git log --oneline --graph --all`

## Commands explained

| Command | Variants used here | What it does |
| --- | --- | --- |
| `git switch -c <name>` | `git switch -c greeting`. Older: `git checkout -b greeting` | Creates a branch at the current commit and switches to it (same as `git branch greeting` + `git switch greeting`). |
| `git switch <name>` | `git switch master`. Older: `git checkout master` | Moves `HEAD` to the branch and updates the working directory to that branch's snapshot. |
| `git branch` / `git branch -v` | | Lists branches (`*` marks the current one); `-v` shows the commit each branch points to. |
| `git add` / `git commit -m` | `git add greeting.txt`, `git add README.md`, `git commit -m "..."` | Stage changes and record them as a new commit on the current branch. |
| `git log --oneline --graph --all` | | Shows every branch as a graph. Here it shows the history forking into two lines, and after the merge joining back together. |
| `git diff <branchA> <branchB>` | `git diff master greeting` | Shows changes that turn `branchA`'s snapshot into `branchB`'s. Note this compares the two **tips**, so changes made on `master` (README.md) appear as deletions. Use `git diff master...greeting` (three dots) to see only what `greeting` changed since the branches split. |
| `git merge <branch>` | `git merge greeting`, `git merge --no-edit greeting` | Merges `<branch>` into the current branch. Because both branches have new commits, git performs a **three-way merge** and creates a merge commit; it opens your editor with the default message `Merge branch 'greeting'` (save and close to accept). `--no-edit` accepts the default message without opening the editor. `git merge --abort` cancels a merge that stopped on conflicts. |
| `git branch -d <name>` | `git branch -d greeting` | Deletes the branch pointer once it is merged. The commits stay reachable through the merge commit. |

## Concepts

- **Diverged branches:** after you commit on `greeting` *and* on `master`, each branch has a commit the other doesn't have. A fast-forward is no longer possible, because `master` can't just slide forward without losing its own commit.
- **Three-way merge:** git compares three snapshots: the **merge base** (the common ancestor, "Add content to greeting.txt"), the tip of the current branch (`master`) and the tip of the branch being merged (`greeting`). Changes made on either side relative to the base are combined. You can see the base with `git merge-base master greeting`.
- **Merge commit:** the result is stored in a new commit with **two parents** (the previous `master` tip and the `greeting` tip). `git log --graph` shows the two lines joining at this commit.
- **Conflicts only happen when both sides change the same lines:** here `greeting` changes `greeting.txt` and `master` adds `README.md`, so git combines them automatically.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

All commands are run inside `3-way-merge/exercise` after `source setup.sh`. The setup created `greeting.txt` on `master` with two commits: "Add file greeting.txt" (empty file) and "Add content to greeting.txt" (content `hello`).

1. Create the `greeting` branch and switch to it:

   ```bash
   git switch -c greeting            # older: git checkout -b greeting
   ```

2. Change the greeting, stage and commit:

   ```bash
   echo "Howdy" > greeting.txt
   git add greeting.txt
   git commit -m "Change greeting"
   ```

3. Switch back to `master` and add a README:

   ```bash
   git switch master
   cat greeting.txt                  # hello (master doesn't have the new greeting)
   echo "# Greeting repository" > README.md
   git add README.md
   git commit -m "Add README.md"
   ```

4. Look at the history:

   ```bash
   git log --oneline --graph --all
   ```

   The graph forks: `(HEAD -> master)` "Add README.md" and `(greeting)` "Change greeting" are on separate lines, both coming from "Add content to greeting.txt".

5. Diff the branches:

   ```bash
   git diff master greeting          # greeting.txt changed, README.md shown as removed
   git diff master...greeting        # only the greeting.txt change made on greeting
   ```

6. Merge `greeting` into `master`:

   ```bash
   git merge greeting
   ```

   Your editor opens with the message `Merge branch 'greeting'`; save and close it (or run `git merge --no-edit greeting` to skip the editor). Git reports that the merge was made by the `ort` strategy (`recursive` in older git versions).

7. Look at the history again:

   ```bash
   git log --oneline --graph --all
   cat greeting.txt                  # Howdy
   ls                                # README.md greeting.txt
   ```

   The two lines join in a new top commit `(HEAD -> master) Merge branch 'greeting'`, and `master` now contains both the new greeting and `README.md`. Optionally clean up with `git branch -d greeting`.

</details>

## Real-world use

- This is the normal result of merging a feature branch (or a pull request) into `main` after other work has landed there in the meantime.
- If the merge stops with conflicts, edit the conflicted files, `git add` them and run `git commit` (or `git merge --continue`). Use `git merge --abort` to go back to the state before the merge.
- Alternative: instead of a merge commit you can `git rebase master` on the feature branch to get a linear history. Only rebase branches that you haven't shared; never rewrite history that others have already pulled, and if you must push rewritten history, use `git push --force-with-lease`.
