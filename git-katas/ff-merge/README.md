# Git Kata: Fast-forward Merge

## Setup

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task

You again live in your own branch, this time we will be doing a bit of juggling with branches, to show how lightweight branches are in git.

1. Create a (feature)branch called `feature/uppercase` (yes, `feature/uppercase` is a perfectly legal branch name, and a common convention).
2. Switch to this branch
3. What is the output of `git status`?
4. Edit the greeting.txt to contain an uppercase greeting
5. Add `greeting.txt` files to staging area and commit
6. What is the output of `git branch`?
7. What is the output of `git log --oneline --graph --all`

   *Remember: You want to update the master branch so it also has all the changes currently on the feature branch. The command 'git merge [branch name]' takes one branch as argument from which it takes changes. The branch pointed to by HEAD (currently checked out branch) is then updated to also include these changes.*

8. Switch to the `master` branch
9. Use `cat` to see the contents of the greetings
10. Diff the branches
11. Merge the branches
12. Use `cat` to see the contents of the greetings
13. Delete the uppercase branch

## Useful commands

- `git branch`
- `git branch <branch-name>`
- `git branch -d <branch-name>`
- `git switch`
- `git branch -v`
- `git add`
- `git commit`
- `git commit -m`
- `git merge <branch>`
- `git diff <branchA> <branchB>`
- `git log --oneline --graph --all`

## Commands explained

| Command | Variants used here | What it does |
| --- | --- | --- |
| `git branch <name>` | `git branch feature/uppercase` | Creates a branch at the current commit without switching to it. Slashes are allowed and commonly used to group branches (`feature/...`, `fix/...`). |
| `git switch <name>` | `git switch feature/uppercase`, `git switch master`. Older: `git checkout <name>` | Moves `HEAD` to the branch and updates the working directory to its snapshot. `git switch -c <name>` (older: `git checkout -b <name>`) creates and switches in one step. |
| `git branch` / `git branch -v` | | Lists branches; `-v` also shows the short hash and message of the commit each branch points to. |
| `git add` / `git commit -m` | `git add greeting.txt`, `git commit -m "Uppercase greeting"` | Stage the change and record it as a new commit on the current branch. |
| `git log --oneline --graph --all` | | Shows all branches as a graph. Before the merge you see `feature/uppercase` one commit ahead of `master` on the same straight line. |
| `cat <file>` | `cat greeting.txt` | Shell command: prints the file content, so you can see which version the current branch has. |
| `git diff <branchA> <branchB>` | `git diff master feature/uppercase` | Shows the changes that turn `branchA`'s snapshot into `branchB`'s snapshot. |
| `git merge <branch>` | `git merge feature/uppercase`, `git merge --ff-only feature/uppercase`, `git merge --no-ff feature/uppercase` | Brings the commits of `<branch>` into the **current** branch. If the current branch has no commits of its own since the branches split, git just moves the pointer forward ("Fast-forward"), no new commit is created. `--ff-only` refuses to merge unless a fast-forward is possible; `--no-ff` forces a merge commit even when a fast-forward would work. |
| `git branch -d <name>` | `git branch -d feature/uppercase` | Deletes a branch pointer. `-d` only works if the branch is fully merged, so no commits are lost. `-D` force-deletes even unmerged branches. |

## Concepts

- **Merging always goes *into* the current branch:** you switch to the branch you want to update (`master`), then `git merge` the branch that has the changes (`feature/uppercase`).
- **Fast-forward:** when the current branch is a direct ancestor of the branch being merged (nothing new happened on `master`), git doesn't need to combine anything. It simply moves `master` forward to the same commit as `feature/uppercase`. History stays a straight line and no merge commit is created.
- **Branches are pointers:** after the fast-forward, `master` and `feature/uppercase` point to the same commit. Deleting the feature branch only removes that pointer, the commit stays in `master`'s history.
- **Feature branches:** doing work on a separate branch keeps `master` untouched until the work is finished and ready to be merged.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

All commands are run inside `ff-merge/exercise` after `source setup.sh`. The setup created `greeting.txt` on `master` with two commits: "Add file greeting.txt" (empty file) and "Add content to greeting.txt" (content `hello`).

1. Create the feature branch and switch to it:

   ```bash
   git branch feature/uppercase
   git switch feature/uppercase      # or both at once: git switch -c feature/uppercase
   git status                        # On branch feature/uppercase, nothing to commit
   ```

2. Make the greeting uppercase and commit:

   ```bash
   echo "HELLO" > greeting.txt
   git add greeting.txt
   git commit -m "Uppercase greeting"
   ```

3. Inspect branches and history:

   ```bash
   git branch                        # * feature/uppercase, master
   git log --oneline --graph --all
   ```

   A straight line of three commits: the top one is `(HEAD -> feature/uppercase)` and `master` points to the commit below it.

4. Switch to `master` and compare:

   ```bash
   git switch master
   cat greeting.txt                  # hello
   git diff master feature/uppercase # -hello +HELLO
   ```

5. Merge:

   ```bash
   git merge feature/uppercase
   ```

   Git prints `Updating <hash>..<hash>` followed by `Fast-forward`. No editor opens because no merge commit is created.

6. Check the result:

   ```bash
   cat greeting.txt                  # HELLO
   git log --oneline --graph --all
   ```

   Still a straight line; the top commit now shows `(HEAD -> master, feature/uppercase)`.

7. Delete the merged branch:

   ```bash
   git branch -d feature/uppercase
   git branch                        # only * master is left
   ```

</details>

## Real-world use

- Fast-forward merges are what you get when you merge a finished feature branch into a `main` that hasn't moved, or when you `git pull` and you have no local commits. Use `git pull --ff-only` / `git merge --ff-only` if you want git to stop instead of silently creating a merge commit.
- Some teams prefer `git merge --no-ff` for feature branches so the history keeps a merge commit that shows where the feature started and ended.
- Clean up with `git branch -d` after merging. Prefer `-d` over `-D`: it refuses to delete a branch whose commits are not merged, protecting you from losing work.
