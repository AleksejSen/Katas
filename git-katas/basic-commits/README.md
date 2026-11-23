# Git Kata: Basic Commits
This kata will introduce you to the `git add` and `git commit` commands.

This is a very introductory kata. if you have used `git status`, `git log --oneline --graph`, `git add` and `git commit` extensively you should probably skip it.

You can look at the bottom of this file, if you have not yet done basic git configuration.

## Setup:

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task

1. Use `git status` to see which branch you are on.
2. What does `git log` look like?
3. Create a file
4. What does the output from `git status` look like now?
5. `add` the file to the staging area
6. How does `git status` look now?
7. `commit` the file to the repository
8. How does `git status` look now?
9. Change the content of the file you created earlier
10. What does `git status` look like now?
11. `add` the file change
12. What does `git status` look like now?
13. Change the file again
14. Make a `commit`
15. What does the `status` look like now? The `log`?
16. Add and commit the newest change

## Useful commands
- `git add`
- `git commit`
- `git commit -m "My commit message"`
- `git log`
- `git log -n 5`
- `git log --oneline`
- `git log --oneline --graph`
- `touch filename` to create a file (or `sc filename ''` in PowerShell)
- `echo content > file` to overwrite file with content (or `sc filename 'content'` in PowerShell)
- `echo content >> file` to append file with content (or `ac filename 'content'` in PowerShell)

## Git Initial Configuration
1. `git config --global user.name "John Doe"`
1. `git config --global user.email "johndoe@example.com`

For the vim scared:
- `git config --global core.editor nano`

For the windows peeps:
- `git config --global core.editor notepad`

Other editor options:
- `git config --global core.editor "atom --wait"`
- `git config --global core.editor "code --wait"`
- `git config --global core.editor "'C:/Program Files/Notepad++/notepad++.exe' -multiInst"`

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

All commands are run inside `basic-commits/exercise` after `source setup.sh`. The setup only runs `git init`, so you start with an empty repository on `master`.

1. Check which branch you are on:

   ```bash
   git status
   ```

   You should see `On branch master` and `No commits yet`.

2. Look at the (empty) history:

   ```bash
   git log
   ```

   Git answers with an error saying that the current branch `master` does not have any commits yet.

3. Create a file and look at the status:

   ```bash
   echo "hello" > file.txt
   git status
   ```

   `file.txt` is listed under *Untracked files*.

4. Stage the file and look at the status:

   ```bash
   git add file.txt
   git status
   ```

   `file.txt` is now under *Changes to be committed* as `new file`.

5. Commit it:

   ```bash
   git commit -m "Add file.txt"
   git status
   git log --oneline
   ```

   Status says `nothing to commit, working tree clean`, and the log shows exactly one commit.

6. Change the file, check status, stage the change:

   ```bash
   echo "second line" >> file.txt
   git status        # modified, under "Changes not staged for commit"
   git add file.txt
   git status        # modified, under "Changes to be committed"
   ```

7. Change the file *again*, then commit:

   ```bash
   echo "third line" >> file.txt
   git commit -m "Add second line"
   ```

   Only the staged change ("second line") is committed.

8. Check status and log:

   ```bash
   git status
   git log --oneline --graph
   ```

   The log shows two commits, but `file.txt` is still listed as *modified / not staged*: the "third line" edit was made after `git add`, so it was not part of the commit.

9. Add and commit the newest change:

   ```bash
   git add file.txt
   git commit -m "Add third line"
   git log --oneline --graph
   ```

   Now the working tree is clean and the log shows three commits in a straight line, with `HEAD -> master` on the newest one.

</details>

