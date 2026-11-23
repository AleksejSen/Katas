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

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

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

