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

## Commands explained

| Command | Useful variants | What it does |
| --- | --- | --- |
| `git branch` | `git branch -v` | Lists local branches; `*` marks the current one. |
| `git log` | `git log --oneline --graph --all`, `git log master` | Shows commit history. `--oneline` gives one line per commit, `--graph` draws the branch structure, `--all` includes every branch instead of only the current one. `git log master` shows the log of `master` without switching to it. |
| `git switch <branch>` | `git checkout <branch>` (older equivalent) | Moves `HEAD` to another branch and updates the working directory to that branch's files. Example: `git switch uppercase` |
| `git rebase <base>` | `git rebase --abort`, `git rebase --continue` | Takes the commits on the current branch that are not on `<base>`, and *replays* them one by one on top of `<base>`. The result is new commits (new SHAs) with the same changes, and the branch pointer is moved to them. Example: `git rebase master` while on `uppercase` |
| `git merge <branch>` | `git merge --ff-only <branch>` | Integrates `<branch>` into the current branch. If the current branch is a direct ancestor of `<branch>`, git just moves the pointer forward (a *fast-forward*) and creates no merge commit. `--ff-only` refuses to do anything else. |

## Concepts

- **Branches are just pointers:** a branch is a tiny file containing a commit SHA. Creating, moving and switching branches is cheap, which is why git encourages lots of them.
- **Diverged history:** after setup, `master` has "Add readme" and `uppercase` has "Change greeting to uppercase", both on top of "Add content to greeting.txt".
- **Rebase rewrites history:** `git rebase master` replays "Change greeting to uppercase" on top of "Add readme". The old commit is replaced by a new commit with a different SHA, so `uppercase` now looks as if it was started from the newest `master`. The old commit still exists for a while and can be found with `git reflog`.
- **Fast-forward merge:** because `uppercase` now contains everything on `master` plus one commit, merging it into `master` only moves the `master` pointer forward. The history stays a straight line with no merge commit.
- **Rebase vs merge:** merge keeps the true, branching history and adds a merge commit; rebase produces a linear history but changes commit IDs.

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

## Real-world use

- Rebase your feature branch on the latest `main` (`git fetch` then `git rebase origin/main`) before opening a pull request, to get a clean, linear history and resolve conflicts on your side.
- Never rebase commits that others have already pulled; it rewrites their history. If you must update a pushed branch after rebasing your *own* feature branch, use `git push --force-with-lease`, not `--force`.
- If a rebase goes wrong, `git rebase --abort` (during the rebase) or `git reflog` + `git reset --hard <old-sha>` (after it) gets you back.
