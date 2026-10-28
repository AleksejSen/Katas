# Git kata: Amending commits
When we are working, we make a lot of commits.
Sometimes we just forget something obvious that we want to fix quickly.

`git commit --amend` allows us to do that - tinker with the last commit we made.

You can use `git log -p` or `git show` to inspect the contents of commits and file changes that were added to the commits.

## Setup:

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task

1. What does `git status` tell us?
2. What does `git log -p` tell us?
3. Stage the addition of bar.txt
4. Run `git commit --amend`
5. What happened? What does `git log -p` tell us?
6. What happens if you run `git commit --amend` again?

## Useful commands

- `git add`
- `git log --oneline --graph`
- `git log -p`
- `git show`
- `git commit --amend`

## Commands explained

| Command | Useful variants | What it does |
| --- | --- | --- |
| `git status` | `git status -s` (short format) | Shows which files are untracked, modified, or staged. It only reads the repository and changes nothing. Example: after setup, `bar.txt` is listed as untracked (`?? bar.txt`). |
| `git add <file>` | `git add bar.txt`, `git add .` | Copies the current content of a file from the working directory into the staging area (index), so it is included in the next commit. |
| `git log` | `--oneline`, `--graph`, `-p` / `--patch`, `--stat` | Lists the commits reachable from HEAD. `-p` also prints the diff that each commit introduced, and `--stat` prints only the names of the changed files. Example: `git log -p`. |
| `git show [<commit>]` | `git show`, `git show HEAD`, `git show --stat` | Shows one commit (HEAD by default): its metadata, message and diff. |
| `git commit --amend` | `--no-edit` (keep the message), `-m "new message"` | Replaces the last commit with a new one. The new commit is made from the current staging area, has the same parent, and starts with the old message so you can edit it. The old commit is not deleted, but no branch points to it any more (you can still find it with `git reflog`). Example: `git add bar.txt && git commit --amend --no-edit`. |
| `git reflog` | `git reflog show HEAD` | Lists every position HEAD has pointed to. Use it to find the commit as it was before you amended it. |

## Concepts

- **Commits are immutable.** `--amend` does not change the old commit. It creates a **new commit with a new hash** and moves the branch (`master`) to it. Anything that pointed at the old hash (a tag, a remote branch, a colleague's clone) still points at the old commit.
- **Three trees.** The working directory holds your files, the staging area (index) holds what the next commit will contain, and HEAD is the last commit. `git commit --amend` builds the replacement commit from the index, so stage the change you forgot first.
- **Amend only touches the tip.** It only rewrites the most recent commit. To change older commits, use `git rebase -i` (see the squashing and reorder-the-history katas).
- **Amending with nothing staged** still rewrites the commit, which is a handy way to fix only the message. The commit normally gets a new hash because the committer timestamp changes. Within the same second, the hash can come out identical.
- **The reflog is your safety net.** `git reflog` shows `commit (initial)` followed by one `commit (amend)` entry for each amend, so you can always go back with `git reset --hard <old-hash>`.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

1. Set up and inspect the repository.

   ```bash
   source setup.sh        # you are now inside amend/exercise
   git status
   ```

   `foo.txt` is committed. `bar.txt` is **untracked**: it exists on disk but was never added.

2. Look at the history and the patch.

   ```bash
   git log -p
   git log --oneline --graph
   ```

   There is one commit, `feature 73`, and it only adds `foo.txt`. Write down its short hash.

3. Stage the forgotten file.

   ```bash
   git add bar.txt
   git status
   ```

   `bar.txt` is now listed under "Changes to be committed".

4. Amend the last commit.

   ```bash
   git commit --amend          # the editor opens with "feature 73"; save and close
   # or keep the message without opening the editor:
   # git commit --amend --no-edit
   ```

5. Inspect the result.

   ```bash
   git log -p
   git log --oneline
   ```

   There is still **only one commit**, `feature 73`, but now it adds both `foo.txt` and `bar.txt`, and its hash is different from the one you wrote down.

6. Amend again without staging anything.

   ```bash
   git commit --amend -m "Add foo and bar for feature 73"
   git log --oneline
   git reflog
   ```

   The message changes and the commit gets a new hash. `git reflog` shows the original commit and each amended version.

</details>

## Real-world use

- You just committed and noticed a forgotten file, a typo, or a bad commit message: stage the fix and run `git commit --amend` (add `--no-edit` to keep the message).
- During code review, people often amend their latest commit and then update the pull request with `git push --force-with-lease`.
- **Safety:** do not amend a commit that you have already pushed to a shared branch. Other people have the old hash, so their history and yours will diverge. If you must update a pushed commit, use `git push --force-with-lease` rather than `--force`, and only on branches that you own.
