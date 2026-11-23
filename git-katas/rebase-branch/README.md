# Git Kata: rebase branch

## Setup

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task

You again live in your own branch, this time we will be doing a bit of juggling with branches, to show how lightweight branches are in git.

1. Which branches exist?
2. Look at the log for the master branch
3. Switch to the uppercase branch
4. How does the log compare to the log on the master branch?
5. Rebase your uppercase branch with the master (`git rebase master`)
6. What did just happen? Draw it!
7. Now switch to the master branch
8. Merge uppercase into master
9. What does the log look like now?

## Useful commands

- `git switch <branch-name>`
- `git rebase <branch-name>`
- `git log --oneline --graph --all`
- `git merge <branch-name>`

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

1. Which branches exist?

   ```bash
   git branch
   ```

   `master` (current) and `uppercase`.

2. Look at the log on `master`:

   ```bash
   git log --oneline
   ```

   Three commits: "Add readme", "Add content to greeting.txt", "Add file greeting.txt".

3. Switch to `uppercase` and compare:

   ```bash
   git switch uppercase        # older: git checkout uppercase
   git log --oneline
   git log --oneline --graph --all
   ```

   `uppercase` has "Change greeting to uppercase" but not "Add readme"; the graph shows the two branches forking after "Add content to greeting.txt". Note that `README.md` is not in your working directory on this branch.

4. Rebase `uppercase` onto `master`:

   ```bash
   git rebase master
   git log --oneline --graph --all
   ```

   The graph is now a straight line: "Change greeting to uppercase" sits on top of "Add readme", and its SHA has changed. `README.md` now exists and `greeting.txt` contains `HELLO`.

5. Switch to `master` and merge:

   ```bash
   git switch master
   git merge uppercase
   ```

   Git prints `Fast-forward`: no merge commit is created.

6. Look at the final log:

   ```bash
   git log --oneline --graph --all
   ```

   A single straight line of four commits, with both `master` and `uppercase` pointing at "Change greeting to uppercase".

</details>

