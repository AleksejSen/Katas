# Git katas: Interactive rebase with --autosquash option
You have worked on a new feature called Hello World.
This features ends up being complete with both documentation and unit test, but there is a typo in the documentation.

You need to fix it and then rebase to have a beautiful history.

Luckily we have a release tag `v0.0` from just before we started the feature.

There is a way to easily fix it with advanced options for `git commit` and `git rebase`.

## Setup:

1. Run `. setup.sh` (or `.\setup.ps1` in PowerShell)

## Task

1. Explore the repo and the history so you know when the documentation file was added.
2. Fix `README.md` file and add it.
3. Add your commit by using `git commit --fixup=<commit id to be fixed>`.
4. Use `git rebase --autosquash --interactive v0.0` to view the rebase recipe automatically generated.
5. Use `git log` to view your new beautiful history.

### useful commands

- `ls -l`                           # list files
- `tail -n +1 *`                    # show content of all files
- `git log --oneline`               # show history
- `git log --stat`                  # log which files changed
- `git log --patch`                 # log with diff
- `git show <commit id>`            # show changes of a commit
- `git add`                         # add file
- `git commit --fixup=<commit id>`  # commit by autogenerating the message
- `git rebase -i <ref>`             # run the interactive rebase back to <ref> and automaticaly reorder commits

## Commands explained

| Command | Useful variants | What it does |
| --- | --- | --- |
| `ls -l`, `tail -n +1 *` | | Shell commands, not git. They list the files and print their contents, which is how you spot `Helo Wrld` in `README.md`. |
| `git log --oneline` | `--stat`, `--patch`, `--decorate` | Shows the history, newest first. `--stat` shows which files each commit changed, which helps you find the commit that added `README.md`. |
| `git log -- <file>` | `git log --oneline -- README.md` | Shows only the commits that touched that file. This is the quickest way to find the commit you need to fix. |
| `git show <commit>` | `git show HEAD~2` | Shows one commit and its diff, so you can confirm it is the one you want to fix. |
| `git add <file>` | | Stages your corrected `README.md`. |
| `git commit --fixup=<commit>` | `--fixup=:/Add documentation` (the newest commit whose message matches the text), `--squash=<commit>` | Creates a normal commit whose message is `fixup! <subject of target>`. The commit itself is ordinary. Its message is a marker that `--autosquash` recognizes later. `--squash` works the same way but uses `squash! `, so you get to edit the combined message. |
| `git rebase -i --autosquash <base>` | `git rebase -i --autosquash v0.0`, or `git config rebase.autoSquash true` | Opens the interactive rebase todo list with every `fixup!` or `squash!` commit already moved under its target and marked `fixup` or `squash`. Save and close the editor, and the fix is melted into the original commit. |
| `git reset --hard ORIG_HEAD` | | Undoes the rebase you just finished, if you need to. |

## Concepts

- **The fix commit's message carries the instructions.** `--fixup=<id>` copies the target commit's subject after `fixup! `. `--autosquash` matches commits by that subject (or by hash) to know where to move them.
- **fixup vs squash.** `fixup` throws away the fix commit's message, while `squash` lets you edit the combined message. For a typo fix you want `fixup`.
- **Rewriting a commit rewrites everything after it.** Fixing `Add documentation` changes its hash, and therefore the hashes of `Add Unrelated stuff feature` and `Test for feature hello world`. `Hello World feature` and `v0.0` keep theirs.
- **Commits are found by reference.** A hash, `HEAD~2`, or `:/text` (the newest commit whose message matches the text) all work as `<commit id>`.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

1. Set up and explore.

   ```bash
   . setup.sh               # you are now inside exercise/
   ls -l
   tail -n +1 *
   git log --oneline --stat
   ```

   The history, newest first, is `Test for feature hello world`, then `Add Unrelated stuff feature`, `Add documentation`, `Hello World feature` and `Initial commit` (tagged `v0.0`). `README.md` says `# THE Ultimate Helo Wrld program`.

2. Find the commit that added the documentation.

   ```bash
   git log --oneline -- README.md
   git show <hash-of-Add-documentation>
   ```

3. Fix the typo and stage the change.

   ```bash
   # edit README.md in your editor, or:
   sed -i 's/Helo Wrld/Hello World/' README.md
   git diff
   git add README.md
   ```

4. Create a fixup commit that targets the documentation commit.

   ```bash
   git commit --fixup=<hash-of-Add-documentation>
   # or, without copying hashes:
   # git commit --fixup=":/Add documentation"
   git log --oneline
   ```

   A new commit `fixup! Add documentation` is now on top.

5. Let git build the todo list for you.

   ```bash
   git rebase -i --autosquash v0.0
   ```

   The editor shows:

   ```text
   pick <hash> Hello World feature
   pick <hash> Add documentation
   fixup <hash> fixup! Add documentation
   pick <hash> Add Unrelated stuff feature
   pick <hash> Test for feature hello world
   ```

   Just save and close the editor.

6. Check the result.

   ```bash
   git log --oneline --stat
   git show HEAD~2
   ```

   You are back to four commits on top of `v0.0`, with no `fixup!` commit. `Add documentation` now contains `Hello World` and has a new hash.

</details>

## Real-world use

- During code review, a reviewer asks for a change to an earlier commit in your branch. Commit the change with `git commit --fixup=<that commit>`. Just before merging, run `git rebase -i --autosquash <base>` to fold the fixes in.
- Set `git config --global rebase.autoSquash true` so that every `git rebase -i` arranges fixups automatically.
- **Safety:** autosquash rewrites history, so use it on commits that have not been shared yet. If you have already pushed your own feature branch, update it with `git push --force-with-lease`.
