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

## Commands explained

| Command | Useful variants | What it does |
| --- | --- | --- |
| `git log --oneline --graph` | `--decorate`, `--all` | Prints history with one line per commit, newest first, and draws the branch structure. `--decorate` also shows branch and tag names such as `START` and `origin/master`. |
| `git reflog` | `git reflog show master` | Lists where HEAD (or a branch) has pointed, newest first. It is the same as `git log -g --abbrev-commit --pretty=oneline`. After a rebase it still lists the commits from before the rebase. |
| `git rebase -i <base>` | `git rebase -i START`, `git rebase -i HEAD~9` | Opens a "todo list" in your editor with every commit after `<base>`, **oldest first**. You can reorder, drop or edit the lines. Git then replays the commits on top of `<base>` in the new order, creating new commits, and moves the branch to the result. |
| `git rebase --continue` / `--abort` / `--skip` | | If a rebase stops (because of a conflict or an `edit` step), `--continue` resumes it after you have fixed things, `--abort` returns everything to how it was before the rebase, and `--skip` drops the current commit. |
| `git reset --hard <commit>` | `git reset --hard ORIG_HEAD`, `git reset --hard master@{1}` | Moves the branch to `<commit>` and overwrites the staging area and working directory. Use it to undo a finished rebase, using a hash taken from the reflog. |
| `git status -sb` | | Short status that includes how far you are ahead of or behind `origin/master`. |

## Concepts

- **The todo list is a recipe.** In the `git rebase -i` editor, the lines run **top to bottom, oldest first**. This is the opposite of `git log`, which shows the newest commit first. Reordering lines reorders history.
- **Rebasing rewrites commits.** Every replayed commit gets a new hash, because its parent changed. Commits that end up with the same parent and content keep their hash (here, `file1` usually does).
- **Conflicts depend on overlap.** Each commit in this kata adds a different file, so any order applies cleanly. When commits touch the same lines, reordering them can cause conflicts.
- **Refs and tags as bases.** `START` is an annotated tag on the initial commit, so `git rebase -i START` means "everything after the initial commit". `HEAD~9` (nine commits back from HEAD) would select the same range.
- **Undoing a rebase.** The commits from before the rebase are still listed in `git reflog`, and `ORIG_HEAD` points at the old tip, so `git reset --hard ORIG_HEAD` undoes a rebase you just finished.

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

## Real-world use

- Before opening a pull request, reorder your local commits so related changes sit together and the story is easy to review.
- Combine reordering with `squash`/`fixup` to put a "fix typo" commit right after the commit it fixes, and melt it in.
- **Safety:** only reorder commits that you **have not pushed** to a shared branch (here, everything after `origin/master`). If you rewrite pushed commits on your own branch, update the remote with `git push --force-with-lease`.
