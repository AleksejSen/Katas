# Git Kata: Basic Branching

## Setup

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task

You again live in your own branch, this time we will be doing a bit of juggling with branches, to show how lightweight branches are in git.
Hint: `git switch` will make you switch from one branch to another.

1. Use `git branch` to see the two branches that are relevant for this exercise
2. What branch are you on?
3. Use `git branch mybranch` to create a new branch called _mybranch_
4. Use `git branch` again to see the new branch created.
5. Use `git switch mybranch` to switch to your new branch.
6. How does the output from `git status` change when you switch between the _master_ and the new branch that you have created?
7. How does the workspace change when you change between the two branches?
8. Make sure you are on your _mybranch_ branch before you continue.
9. Create a file called `file1.txt` with your name.
10. `Add` the file and `commit` with this change.
11. Use `git log --oneline --graph` to see your branch pointing to the new commit.
12. Switch back to the branch called _master_.
13. Use `git log --oneline --graph` and notice how the commit you made on the _mybranch_ branch is missing on the _master_ branch.
14. Make a new file called `file2.txt` and commit that file.
15. Use `git log --oneline --graph --all` to see your branch pointing to the new commit, and that the two branches now have different commits on them.
16. Switch to your branch _mybranch_.
17. What happened to your working directory? Can you see your `file2.txt`?
18. Use `git diff mybranch master` to see the difference between the two branches.

## Useful commands

- `git switch`
- `git switch -c`
- `git log --oneline --graph`
- `git branch`
- `git diff`

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

All commands are run inside `basic-branching/exercise` after `source setup.sh`. The setup created `dummy.txt` in one commit ("dummy commit") on `master`, created the branch `second-branch` at the same commit, and switched back to `master`.

1. List branches:

   ```bash
   git branch
   ```

   You see `* master` and `second-branch`. The `*` shows you are on `master`.

2. Create a branch and list again:

   ```bash
   git branch mybranch
   git branch
   ```

   Three branches now, but you are still on `master`.

3. Switch to the new branch and compare:

   ```bash
   git switch mybranch
   git status            # On branch mybranch
   ls                    # dummy.txt, same as on master
   ```

   Only the branch name in `git status` changes. The working directory is identical because both branches point to the same commit.

4. Commit a file on `mybranch`:

   ```bash
   echo "Your Name" > file1.txt
   git add file1.txt
   git commit -m "Add file1.txt"
   git log --oneline --graph
   ```

   The top commit is labelled `(HEAD -> mybranch)`; below it the "dummy commit" with `(master, second-branch)`.

5. Switch back to `master`:

   ```bash
   git switch master
   git log --oneline --graph
   ls
   ```

   Only the "dummy commit" is listed, and `file1.txt` is gone from the directory: it only exists on `mybranch`.

6. Commit a different file on `master`:

   ```bash
   echo "something" > file2.txt
   git add file2.txt
   git commit -m "Add file2.txt"
   git log --oneline --graph --all
   ```

   The graph now forks: `mybranch` and `master` each have their own commit on top of the "dummy commit" (where `second-branch` still points).

7. Switch to `mybranch` and look at the files:

   ```bash
   git switch mybranch
   ls                    # dummy.txt file1.txt  (no file2.txt)
   ```

8. Compare the branches:

   ```bash
   git diff mybranch master
   ```

   The diff shows `file1.txt` as deleted and `file2.txt` as added, because that is what turns the `mybranch` snapshot into the `master` snapshot.

</details>

