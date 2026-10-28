# Git Kata: Basic stashing

## Setup:

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task

You are working on your project. You've staged some work and have some unstaged work as well.
Suddenly, you're made aware that a bug has made it to production. You'll stash your work, fix the bug and get back to your original work.

1. Explore the repo
   1. What work do you have in the working directory?
   2. What work do you have staged ?
   3. What does the commit log look like ?
   >*Notice that file.txt has some staged changes (i.e. changes in the index) and unstaged changes (changes in the working directory)*
2. Use `git stash` to stash your current work.
   1. Now, what work do you have in the working directory?
   2. What work do you have staged ?
   3. What does the commit log look like ?
   4. What does the stash list look like ?
3. Fix the typos in bug.txt on master and commit your changes.
4. Now to get back to your work, apply the stash to master.
   1. What work do you have in the working directory?
   2. What work do you have staged ?
   >*Oops. All our changes are unstaged now. This may be undesirable and unexpected*
5. Undo our changes with `git reset --hard HEAD`. This is an unsafe command as it will remove files from your index and working directory permanently, but we have our changes safely stashed so we're ok. Review the [reset](reset/README.md) kata if you're unsure of what happens here.
6. Apply the stash to master with the `--index` option.
   1. What work do you have in the working directory?
   2. What work do you have staged ?
   >*Ok, back to where we were!*
7. We won't need the stash anymore. Drop it.
   1. What does the stash list look like ?
   2. What does the commit log look like ?



## Useful commands

- `git status`
- `git status -s`
- `git diff`
- `git diff master`
- `git stash`
- `git stash list`
- `git stash apply`
- `git stash apply --index`
- `git stash drop`
- `git log --oneline --all --graph`
- `git commit`
- `git add`

## Commands explained

| Command | Useful variants | What it does |
| --- | --- | --- |
| `git status` | `git status -s` | Shows staged, unstaged and untracked changes. In short format, the first column is the staging area and the second is the working directory, so `MM file.txt` means "modified and staged, then modified again". |
| `git diff` | `git diff --staged` (also `--cached`), `git diff master`, `git diff HEAD` | `git diff` compares the working directory with the staging area (unstaged changes). `--staged` compares the staging area with HEAD (what you are about to commit). `git diff master` (or `HEAD`) compares the working directory with that commit, so it shows staged and unstaged changes together. |
| `git stash` | `git stash push -m "msg"`, `-u` (also stash untracked files) | Saves your staged and unstaged changes to tracked files as a special commit on `refs/stash`, then resets the working directory and staging area to HEAD. You get a clean tree without losing work. |
| `git stash list` | | Lists the saved stashes, newest first, as `stash@{0}`, `stash@{1}` and so on. |
| `git stash show` | `git stash show -p stash@{0}` | Shows which files (or, with `-p`, which changes) a stash contains. |
| `git stash apply` | `git stash apply stash@{1}` | Re-applies the stashed changes to your current working directory and **keeps** the stash. By default everything comes back **unstaged**. |
| `git stash apply --index` | | Like `apply`, but it also restores what was staged, so your staged and unstaged split comes back exactly as it was. |
| `git stash drop` | `git stash drop stash@{0}` | Deletes a stash from the list. |
| `git stash pop` | `git stash pop --index` | Runs `apply` and then `drop` in one step. If applying causes a conflict, the stash is kept. |
| `git reset --hard HEAD` | | Throws away **all** staged and unstaged changes to tracked files. It cannot be undone for uncommitted work, so make sure your work is stashed or committed first. |
| `git add` / `git commit` | `git commit -am "msg"` | Stage and record changes. `-a` stages all modified tracked files before committing. |
| `git log --oneline --all --graph` | | Shows every ref, including the stash. A stash appears as a small merge-like commit (`WIP on master: ...`) that hangs off the commit you stashed from. |

## Concepts

- **Three places for changes.** A file can have changes in the staging area and different changes in the working directory at the same time. In this kata, `file.txt` shows as `MM` and `fix.txt` as ` M`.
- **A stash is a commit.** `git stash` records the staging area and the working directory as commits on the special ref `refs/stash`, and the stash list is that ref's reflog. This is why `git log --all` shows it.
- **Apply does not restore staging by default.** Plain `git stash apply` merges everything back into the working directory as unstaged changes. Use `--index` to rebuild the exact staged and unstaged state.
- **apply vs pop.** `apply` keeps the stash, so you can apply it again. `pop` removes it after a successful apply. Neither one requires you to be on the same commit as when you stashed.
- **Untracked files are not stashed by default.** Use `git stash -u` to include them. In this kata every changed file is already tracked.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

1. Set up and explore.

   ```bash
   source setup.sh           # you are now inside exercise/
   git status -s             # MM file.txt,  M fix.txt
   git diff                  # unstaged: "did not stage yet" line in file.txt, new text in fix.txt
   git diff --staged         # staged: "some changes I made and staged" in file.txt
   git log --oneline         # add bug.txt, Initial commit
   ```

2. Stash everything.

   ```bash
   git stash
   git status -s             # nothing: the tree is clean
   git stash list            # stash@{0}: WIP on master: <hash> add bug.txt
   git log --oneline --all --graph   # the stash commits hang off "add bug.txt"
   ```

3. Fix the bug and commit it.

   ```bash
   echo "this file has some typos" > bug.txt
   git add bug.txt
   git commit -m "Fix typos in bug.txt"
   ```

4. Apply the stash in the naive way.

   ```bash
   git stash apply
   git status -s             #  M file.txt   M fix.txt  (everything is unstaged)
   ```

5. Undo that. The stash is still saved, so it is safe to throw these changes away.

   ```bash
   git reset --hard HEAD
   git stash list            # stash@{0} is still there
   ```

6. Apply the stash again, this time restoring the staging area too.

   ```bash
   git stash apply --index
   git status -s             # MM file.txt   M fix.txt  (back to the original state)
   ```

7. Drop the stash.

   ```bash
   git stash drop
   git stash list            # empty
   git log --oneline --all --graph   # Fix typos in bug.txt, add bug.txt, Initial commit
   ```

   As a shortcut, `git stash pop --index` combines steps 6 and 7.

</details>

## Real-world use

- An urgent bug or review request comes in while your work is half done. Run `git stash`, switch branch (`git switch hotfix`), fix it, switch back and run `git stash pop --index`.
- Use `git stash` to carry uncommitted changes to another branch: stash, `git switch other-branch`, then `git stash pop`.
- **Safety tips:**
  - Name your stashes with `git stash push -m "what this is"`.
  - Do not leave stashes lying around for weeks; turn long-lived work into a commit on a branch instead.
  - Before running `git reset --hard`, double-check with `git stash list` that your work is saved.
