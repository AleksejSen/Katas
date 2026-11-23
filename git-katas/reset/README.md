# Git katas: Git reset
We can manipulate the History very much so. We should only ever tinker with our local history. As publicly release commits must expect to be immutable.

We use reset to unstage change, but we can also do many more different things.

## Setup

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## Task

1. How does your working directory look like?
2. What does your log look like? What does your stage look like?
3. Try to run `git reset --soft HEAD~1`
4. What happens to your working directory, your log and your stage?
5. Run `git reset --mixed HEAD~1`
6. What happens to your working directory, your log and your stage?
7. Run `git reset --hard HEAD~1`
8. What happens to your working directory, your log and your stage?
9. Now try to use `git revert HEAD~1`
10. What happens to your working directory, your log and your stage?

## Useful commands

- `git log --oneline`
- `git commit --amend`
- `git status`
- `git reset --soft`
- `git reset --mixed`
- `git reset --hard`
- `git revert`

## Further explanation

The following is taken from Recap section of [https://git-scm.com/book/en/v2/Git-Tools-Reset-Demystified].
The reset command overwrites these three trees in a specific order, stopping when you tell it to:
1. Move what the branch HEAD points to (stop here if --soft)
2. Make the stage look like HEAD (stop here unless --hard)
3. Make the working directory look like the stage

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

1. Look at the starting state:

   ```bash
   ls                    # 1.txt ... 10.txt
   git log --oneline     # ten commits, "10" on top
   git status            # nothing to commit, working tree clean
   ```

2. Soft reset one commit:

   ```bash
   git reset --soft HEAD~1
   git log --oneline     # top commit is now "9"
   git status            # 10.txt is listed under "Changes to be committed"
   ls                    # 10.txt is still there
   ```

   Only the branch moved. The change from commit "10" is still staged.

3. Mixed reset one more commit:

   ```bash
   git reset --mixed HEAD~1
   git log --oneline     # top commit is now "8"
   git status            # 9.txt and 10.txt are untracked, nothing staged
   ls                    # all files still on disk
   ```

   The branch moved and the index now matches commit "8", so the files from "9" and "10" are no longer known to git, but they are still on disk.

4. Hard reset one more commit:

   ```bash
   git reset --hard HEAD~1
   git log --oneline     # top commit is now "7"
   git status            # 9.txt and 10.txt still untracked
   ls                    # 8.txt is gone, 9.txt and 10.txt remain
   ```

   `8.txt` was tracked in commit "8", so `--hard` removed it from disk. `9.txt` and `10.txt` were untracked, so reset left them alone.

5. Revert:

   ```bash
   git revert HEAD~1     # reverts commit "6"; save the message in the editor (or add --no-edit)
   git log --oneline     # new top commit: Revert "6"
   git status            # still only the untracked 9.txt and 10.txt
   ls                    # 6.txt is gone
   ```

   Revert did not move the branch back. It added a new commit that deletes `6.txt`, and the index and working directory were updated to match.

6. Bonus: get everything back with the reflog:

   ```bash
   git reflog                    # find the entry for commit "10"
   git reset --hard <sha-of-10>  # or: git reset --hard HEAD@{4}
   ```

   (Use the entry you see in your reflog; the exact `HEAD@{n}` number depends on what you ran.) All ten files are back and the log shows commits 1 to 10 again. Note that `--hard` silently overwrote the untracked `9.txt` and `10.txt` because commit "10" tracks files with those names.

</details>

