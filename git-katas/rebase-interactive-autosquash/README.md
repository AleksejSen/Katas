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

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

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

