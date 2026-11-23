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

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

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

