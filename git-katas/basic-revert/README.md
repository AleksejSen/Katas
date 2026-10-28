# Git Kata: Basic revert
## Setup:

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task

In this task a few changes snuck in, that we'd like to get out. Our history is public, so we can't just change it. Rather we need to use revert to remove the unwanted changes in a safe way.

1. Use `git log --oneline` to look at the history
2.  Use `cat` to view the content of `greeting.txt`
3.  Use `git revert` on the newest commit, to remove the changes the last commit added
4.  Use `git log --oneline` to view the history
5.  Did the revert command add or remove a commit?
6.  Use `cat` to view the content of `greeting.txt`
7.  Use `ls` to see the content of the workspace
8.  Use `git log --oneline` to find the sha of the commit adding credentials to the repository
9.  Use `git revert` to revert the commit that added the credentials
10. Use `git log --oneline` to view the history
11. Use `ls` to see the content of the workspace
12. How many commits were added or changed by the last revert?
13. Use `git show` with the sha of the commit you reverted to see that the credentials file is stilll in the history
14. As you have now reverted the credentials file, so it is removed from your working directory, is it also removed from git?

## Useful commands
- `git revert <ref>`
- `git log --oneline`
- `git show <ref>`

## Commands explained

| Command | Useful variants | What it does |
| --- | --- | --- |
| `git log --oneline` | `git log --oneline --stat` | Lists commits newest first, one per line (short SHA + message). `--stat` also shows which files each commit touched, handy for finding the commit that added `credentials.txt`. |
| `git revert <ref>` | `git revert HEAD`, `git revert <sha>`, `--no-edit`, `--no-commit` | Creates a **new** commit that applies the exact opposite of the changes in `<ref>`. Existing history is not changed, so it is safe on shared/public branches. It updates the working directory and the staging area to match. `--no-edit` accepts the default message `Revert "<original message>"`. |
| `git show <ref>` | `git show <sha>`, `git show <sha>:credentials.txt` | Shows a commit's metadata and its diff. `git show <sha>:<path>` prints a file as it was in that commit, which proves old content is still stored in git. |
| `cat <file>` / `ls` | | Plain shell commands to look at the current file content and the files in the working directory. |

`<ref>` can be a SHA (e.g. `fd8b8db`), a branch name, `HEAD` (the current commit) or a relative ref like `HEAD~2` (two commits before `HEAD`).

## Concepts

- **Revert adds, it does not delete:** `git revert` never removes commits. It records a new "undo" commit on top, so history only grows. That is why it is safe to use on history that others already have.
- **Revert any commit, not just the last one:** you can revert an old commit (like "Add credentials to repository") as long as later commits did not touch the same lines; otherwise you get a conflict to resolve, just like a merge.
- **History is forever (sort of):** after reverting, `credentials.txt` is gone from the working directory and from the latest commit, but the original commit still contains it. Anyone with the repository can run `git show` on that commit and read the password.
- **Revert vs reset:** `git reset` moves the branch pointer back and drops commits from the branch (rewriting history); `git revert` keeps history and adds a compensating commit.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

1. Look at the history and the file:

   ```bash
   git log --oneline
   cat greeting.txt
   ```

   Four commits: "Overwrite greeting.txt", "Add content to greeting.txt", "Add credentials to repository", "Add file greeting.txt". The file contains the "This should have been appended..." text.

2. Revert the newest commit:

   ```bash
   git revert HEAD          # an editor opens with the message; save and close, or add --no-edit
   git log --oneline
   cat greeting.txt
   ```

   A **new** commit `Revert "Overwrite greeting.txt"` was added (five commits now), and `greeting.txt` again contains `Original file content`.

3. Look at the workspace and find the credentials commit:

   ```bash
   ls                       # credentials.txt  greeting.txt
   git log --oneline        # note the SHA of "Add credentials to repository"
   ```

4. Revert the credentials commit (use the SHA you found, or a relative ref):

   ```bash
   git revert <sha-of-add-credentials>
   # equivalent here: git revert HEAD~3
   git log --oneline
   ls
   ```

   One more commit, `Revert "Add credentials to repository"`, was added; no existing commit was changed. `credentials.txt` is gone from the working directory.

5. Check that the secret is still in history:

   ```bash
   git show <sha-of-add-credentials>
   git show <sha-of-add-credentials>:credentials.txt   # prints supersecretpassword
   ```

   Answer to the last question: no, the file is not removed from git. It is only removed from the latest version.

</details>

## Real-world use

- Use `git revert` to undo a bad commit that is already pushed to a shared branch (e.g. a feature that broke production), because it does not force anyone to rewrite their history.
- Reverting a commit with a secret does **not** make the secret safe. Rotate the password/token immediately; purging it from history needs history-rewriting tools (e.g. `git filter-repo`) and a force-push, and copies may already exist elsewhere.
- To revert a merge commit you must tell git which parent is the "mainline": `git revert -m 1 <merge-sha>`.
