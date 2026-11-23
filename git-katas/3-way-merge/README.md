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

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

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

