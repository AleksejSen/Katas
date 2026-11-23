# gitkatas
## Kata 7: Reordering history
The commits here have obviously been made by a mad man.
Unfortunately they actually contain useful information - it's just that the history is weird.
You should fix this such that our `git log` looks great!

## Setup

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## Task

Reorder the history such that it actually makes sense - add the files in the order that matches their name.

1. Use `git log --oneline --graph` to view the commits
2. Also try `git reflog` to view the commits. `git reflog` defaults to `git reflog show` and this is an alias for `git log -g --abbrev-commit --pretty=oneline`
3. Use `git rebase -i <after-this-commit>` to reorder the commits. There are commments in the file you edit that explain the commands available.
4. Use `git log --oneline --graph` to view the result

### useful commands

- `git rebase -i <after-this-commit>`
- `git log --oneline --graph`
- `git reflog`

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

1. Set up and look at the messy history.

   ```bash
   source setup.sh        # creates remote/ and clones it into exercise/
   git log --oneline --graph --decorate
   ```

   Reading from the bottom up, you see `Initial commit` (tagged `START`, and the same as `origin/master`), followed by `file1`, `file9`, `file8`, `file3`, `file4`, `file5`, `file2`, `file6` and `file7` at the top.

2. Compare this with the reflog.

   ```bash
   git reflog
   ```

   It shows each `commit:` step from the setup script, newest first.

3. Start an interactive rebase on top of the `START` tag.

   ```bash
   git rebase -i START
   ```

   The editor lists nine `pick` lines in the original order (`file1`, `file9`, `file8` and so on). Move the lines so they read like this (your hashes will differ):

   ```text
   pick a67f67a file1
   pick e5ac401 file2
   pick 39312b8 file3
   pick 137c10b file4
   pick c970ce7 file5
   pick 6b540fa file6
   pick 7322482 file7
   pick e284964 file8
   pick 3a6bf68 file9
   ```

   Save and close the editor. Git prints `Successfully rebased and updated refs/heads/master.`

4. Check the result.

   ```bash
   git log --oneline --graph --decorate
   git status -sb
   ```

   The history now reads `file1` to `file9` from the bottom up. Your branch is `ahead 9` of `origin/master`. Only the initial commit was pushed, so you rewrote local commits only.

5. Optional: undo and redo the rebase.

   ```bash
   git reset --hard ORIG_HEAD   # back to the messy order
   git rebase -i START          # try again
   ```

</details>

