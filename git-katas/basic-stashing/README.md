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

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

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

