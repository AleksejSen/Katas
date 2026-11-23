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

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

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

