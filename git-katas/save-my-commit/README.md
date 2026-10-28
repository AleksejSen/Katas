# Git Kata: Save my commit

In this repository we had added the holy grail in `holygrail.txt`. Unfortunately, we reset our `master` branch to the initial commit. Now it is time to recover from the mistake.

## Setup

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task

We just reset the `master` branch to the initial commit. We will recover the lost work.

1. Use `git log` to see that the history is brief
2. Use `ls` to verify that `holygrail.txt` is not in the workspace
3. Use `git reflog` to find the commit that added `holygrail.txt`
4. Use `git reset --hard` to recover our history and work
5. Use `git log` and `ls` to see the recovered work
6. Undo your solution by running `git reset --hard initial-commit`
7. Use `git cherry-pick` to restore `holygrail.txt`
8. Compare history and workspace to the solution using reset
9. Again, undo your solution using `git reset --hard initial-commit` 
10. Force the Git garbage collector to run with `git gc`
11. Try to restore the holy grail using one of the previous solutions

## Relevant git commands
- `git reflog`
- `git cherry-pick`
- `git reset --hard`
- `git log`

## Commands explained

| Command | Important flags / variants | What it does |
|---|---|---|
| `git log` | `--oneline`, `--all` | Shows the history reachable from `HEAD` (or all refs with `--all`). Commits that no branch/tag points to are not shown, so after the reset they look "gone". |
| `git reflog` | `git reflog show <branch>`, `HEAD@{n}` | Lists every position `HEAD` has had in this local repository (commits, resets, checkouts...), newest first. Each entry can be used as `HEAD@{n}`. Example: `git reflog` |
| `git reset --hard <commit>` | `--soft`, `--mixed` (default) | Moves the current branch (and `HEAD`) to `<commit>`. `--hard` also overwrites the staging area and working directory to match it; `--mixed` resets only the index; `--soft` only moves the branch. Example: `git reset --hard HEAD@{1}` |
| `git cherry-pick <commit>` | `A..B` ranges, `--no-commit` | Creates a **new** commit on the current branch that applies the same changes as `<commit>`. The new commit has a different hash. Example: `git cherry-pick 1d33233` |
| `git gc` | `--prune=now` | Housekeeping: compresses objects and deletes *unreachable* objects that are older than the grace period. Commits still referenced by the reflog count as reachable. |
| `git tag` | | `initial-commit` is a tag created by setup so you can easily return: `git reset --hard initial-commit`. |

## Concepts

- **Commits are not deleted by reset**: a branch is just a pointer. `git reset --hard HEAD~3` moved `master` back, but the three newer commits still exist in the object database; they are only unreachable from any branch.
- **The reflog is your safety net**: it records where `HEAD` and each branch pointed over time, so you can find "lost" commit hashes. It is local only (not pushed or cloned) and entries expire (by default 90 days, 30 days for unreachable commits).
- **Reset vs. cherry-pick**: `reset` moves the branch back to the *original* commits (same hashes, full history). `cherry-pick` copies the changes of chosen commits as *new* commits on top of where you are.
- **Garbage collection**: `git gc` only removes objects that are unreachable *and* no longer referenced by the reflog (and older than the prune grace period), so a plain `git gc` will not destroy your lost commits right away.
- **`--hard` is destructive for uncommitted work**: anything in the working directory that was never committed is lost; the reflog only knows about commits.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

Start inside `exercise/` after `source setup.sh`. Setup made four commits ("Initial commit" tagged `initial-commit`, "add relevant fact", "add indispensable truth!", "found the holy grail") and then ran `git reset --hard HEAD~3`.

1. Look at the current state:

   ```bash
   git log --oneline   # only "Initial commit"
   ls                  # only thing.txt
   ```

2. Find the lost commit:

   ```bash
   git reflog
   ```

   You will see something like:
   `HEAD@{0}: reset: moving to HEAD~3`, `HEAD@{1}: commit: found the holy grail`, ... Note the hash of "found the holy grail".

3. Recover with reset:

   ```bash
   git reset --hard HEAD@{1}     # or: git reset --hard <hash-of-holy-grail>
   git log --oneline
   ls
   ```

   All four commits are back with their original hashes; `file.txt` and `holygrail.txt` exist again.

4. Undo, then recover with cherry-pick instead:

   ```bash
   git reset --hard initial-commit
   git cherry-pick <hash-of-holy-grail>
   git log --oneline
   ls
   ```

   History is now "Initial commit" + one *new* commit "found the holy grail" (different hash). Only `holygrail.txt` came back; `file.txt` did not, because its commits were not picked. To pick all three: `git cherry-pick initial-commit..<hash-of-holy-grail>`.

5. Undo again and run garbage collection:

   ```bash
   git reset --hard initial-commit
   git gc
   git reflog            # the "found the holy grail" entry is still there
   git reset --hard <hash-of-holy-grail>
   ls
   ```

   Recovery still works: the commit is referenced by the reflog, so `git gc` keeps it. (Only after the reflog entries expire, or with `git reflog expire --expire-unreachable=now --all` followed by `git gc --prune=now`, would it really be gone.)

</details>

## Real-world use

- Recover from a wrong `git reset --hard`, a botched rebase (`git reflog` then `git reset --hard HEAD@{n}`), or a deleted branch (`git switch -c rescued <hash>`).
- Use `git cherry-pick` to copy a single fix to another branch, e.g. a hotfix onto a release branch.
- Safety tip: before risky operations, create a backup branch (`git branch backup`), and never `reset --hard` a branch that others already pulled; prefer `git revert` for shared history.
