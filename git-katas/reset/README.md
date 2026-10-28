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

## Commands explained

| Command | Useful variants | What it does |
| --- | --- | --- |
| `git log --oneline` | `git log --oneline --all` | Shows the commits reachable from `HEAD`, one per line. Use it after each reset to see the branch pointer move back. |
| `git status` | `git status -s` | Shows what is staged (in the index), what is modified but unstaged, and what is untracked. This is how you "see your stage". |
| `git reset --soft <commit>` | `git reset --soft HEAD~1` | Moves the current branch (and `HEAD`) to `<commit>`. The staging area and working directory are **not** touched, so the changes from the undone commits appear as staged, ready to be committed again. |
| `git reset --mixed <commit>` | `git reset HEAD~1` (mixed is the default), `git reset <file>` | Moves the branch **and** resets the staging area to match `<commit>`. Your files stay as they are, so the undone changes show up as unstaged / untracked. `git reset <file>` (or the modern `git restore --staged <file>`) only unstages a file. |
| `git reset --hard <commit>` | `git reset --hard HEAD~1` | Moves the branch, resets the staging area **and** overwrites tracked files in the working directory. Uncommitted changes to tracked files are lost. Untracked files are left alone. |
| `git revert <commit>` | `git revert HEAD~1`, `--no-edit` | Creates a new commit that undoes the changes of `<commit>`. History is not rewritten. |
| `git commit --amend` | `git commit --amend --no-edit` | Replaces the last commit with a new one that includes what is currently staged (and/or a new message). It is a shortcut for "soft reset one commit and commit again". |
| `git reflog` | | Lists where `HEAD` has been. Use it to find a commit SHA after a reset "lost" it, then `git reset --hard <sha>` to go back. |

`HEAD~1` means "the parent of the commit `HEAD` points to"; `HEAD~3` is three commits back.

## Concepts

- **Three trees:** git juggles three versions of your files: the **HEAD** commit (last commit on the branch), the **index / staging area** (what will go into the next commit) and the **working directory** (the files on disk). `reset` modes differ only in how many of these they update (see "Further explanation" above).
- **Soft / mixed / hard:** `--soft` changes only HEAD; `--mixed` changes HEAD and index; `--hard` changes all three. The more trees you reset, the more uncommitted work you can lose.
- **Reset rewrites history; revert does not:** reset moves the branch pointer back, so commits disappear from `git log`. Revert adds a new commit. Use reset only for local, unpushed commits.
- **Nothing is lost immediately:** commits "removed" by reset are still in the repository and visible in `git reflog` for a while (90 days by default for reachable reflog entries, 30 for unreachable). Uncommitted changes wiped by `--hard`, however, are gone.
- **Untracked files survive `--hard`:** reset only touches files git tracks; that is why files that became untracked after a mixed reset are still there afterwards.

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

## Real-world use

- `git reset --soft HEAD~3` then `git commit` is a quick way to squash your last three local commits into one.
- `git reset <file>` / `git restore --staged <file>` unstages something you added by mistake; `git reset --hard` throws away a failed experiment.
- Only reset commits that you have not pushed. For shared history use `git revert`. If you did reset a pushed branch of your own, push with `git push --force-with-lease`, and run `git status` / `git stash` before any `--hard` reset so you don't lose uncommitted work.
