# gitkatas
## Advanced interactive rebase
You have worked on a new feature called Hello World.
This features ends up being complete with both documentation and unit test, but there are a few problems.
The history looks really messy, with lots of small half-finished steps, and there are things included that should never have been there.

You should fix this such that your `git log` looks great!

To do this we will use our good friend `git rebase --interactive`

Luckily we have a release tag `v0.0` from just before we started the feature.

As this is an advanced exercise, there are no specific steps to follow and no single solution.

## Setup:

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## Task

1. Explore the repo and the history so you know what happened
2. Use `git rebase --interactive v0.0` to let you edit the "recipe" for the entire feature development.
3. Clean up the history such that it actually makes sense. Try to use as many of the rebase "features" (e.g. reword, squash, fixup, drop) as possible. You decide yourself if you want to rewrite the whole thing in one go, or apply a few changes first, then run a new `git rebase --interactive v0.0` to keep cleaning.

### useful commands

- `ls -l`                 # list files
- `tail -n +1 *`          # show content of all files
- `git log --oneline`     # show history
- `git log --stat`        # log which files changed
- `git log --patch`       # log with diff
- `git rebase -i <ref>`   # run the interactive rebase back to <ref>

## Commands explained

### Inspecting the repo

| Command | Useful variants | What it does |
| --- | --- | --- |
| `ls -l`, `tail -n +1 *` | | Shell commands, not git. They list the files and print every file with a `==> name <==` header so you can see the current content. |
| `git log --oneline` | `--decorate`, `--graph` | Prints a compact history, newest first. Use it to see the tag `v0.0` and the ten feature commits. |
| `git log --stat` | | Shows which files each commit changed. Use it to find the commit that added `private.secret` and the one that also added `other.code`. |
| `git log --patch` (`-p`) | `git log -p -- hello.code` | Shows the full diff of each commit. You can limit it to one file with `-- <path>`. |
| `git show <commit>` | `git show HEAD~3` | Shows a single commit and its diff. |

### Running the rebase

| Command | Useful variants | What it does |
| --- | --- | --- |
| `git rebase -i <ref>` | `git rebase --interactive v0.0` | Opens the todo list ("recipe") of all commits after `<ref>`, oldest first. Change the word in front of each line to tell git what to do, then save and close the editor. Git rebuilds the history and moves `master` to the result. |

### Todo list commands

| Command | Useful variants | What it does |
| --- | --- | --- |
| `pick` (`p`) | | Keep the commit as it is. |
| `reword` (`r`) | | Keep the changes, but open the editor so you can change the message. |
| `squash` (`s`) | | Melt this commit into the commit above it and open the editor with both messages so you can combine them. |
| `fixup` (`f`) | `fixup -C` (keep this commit's message instead) | Like `squash`, but silently discards this commit's message. |
| `drop` (`d`) | or delete the line | Remove the commit from the history completely. |
| `edit` (`e`) | | Apply the commit and then pause the rebase so you can amend or split it, for example with `git reset HEAD^` followed by several commits. |

### Controlling and recovering

| Command | Useful variants | What it does |
| --- | --- | --- |
| `git rebase --continue` / `--abort` | | `--continue` resumes after an `edit` stop or a resolved conflict. `--abort` restores the branch exactly as it was before the rebase. |
| `git reset HEAD^` | (mixed reset, which is the default) | During an `edit` stop, this moves HEAD back one commit and keeps that commit's changes as unstaged files, so you can commit them again in smaller pieces. |
| `git reflog` / `git reset --hard ORIG_HEAD` | | Find the history from before the rebase, and jump back to it if you made a mess. |

## Concepts

- **The todo list is a script.** It runs top to bottom, oldest commit first, starting from `v0.0`. Each line produces a new commit, and moving lines around reorders history.
- **squash vs fixup.** Both combine a commit into the line above it. `squash` lets you edit the combined message, while `fixup` keeps only the message of the earlier commit. Use `fixup` for "oops" commits like `I forgot a semicolon`.
- **Splitting a commit.** Mark it `edit`. When the rebase stops, `git reset HEAD^` turns its changes back into uncommitted files. Make several smaller commits, then run `git rebase --continue`. This is how you separate `other.code` from the Hello World work.
- **Dropping commits removes them from the branch, not from the object store.** After you drop `important secret`, the file is gone from `master`'s history. The old commits remain reachable through the reflog until they are garbage-collected, and anyone who already fetched them still has them.
- **Rebasing changes hashes.** Every rewritten commit gets a new hash. `v0.0` and `origin/master` stay where they are, which makes them good, stable bases.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

There are many valid solutions. This one uses two rebase passes.

1. Set up and explore.

   ```bash
   source setup.sh          # creates remote/ and clones it into exercise/
   ls -l
   tail -n +1 *
   git log --oneline --decorate
   git log --stat
   ```

   Things to notice:
   - `Helo Volrd feature`, `Finished HW feature` and `Really made the thingy done` are the same feature built up in steps, with poor messages.
   - `Finished HW feature` also adds the unrelated `other.code`.
   - `debugging` appends `println DEBUG` to `hello.code`.
   - `important secret` adds `private.secret`, which must go.
   - `Add doc - step 1/2/3` are three small steps of one README.
   - `I forgot a semicolon` fixes `Test for feature hello world`.

2. First pass: squash, fix and drop.

   ```bash
   git rebase -i v0.0
   ```

   Edit the todo list so that it looks like this. Keep your own hashes and change only the first word of each line:

   ```text
   reword 8cf130a Helo Volrd feature
   fixup  d4a8ad9 Finished HW feature
   fixup  616f16b Really made the thingy done
   drop   ea5bdd8 debugging
   drop   9afd211 important secret
   reword 2ce699a Add doc - step 1
   fixup  3a416fa Add doc - step 2
   fixup  f897358 Add doc - step 3
   pick   c0564eb Test for feature hello world
   fixup  7f5fac3 I forgot a semicolon
   ```

   Save and close the editor. Git opens the editor again for each `reword`. Use messages such as `Add Hello World feature` and `Add Hello World documentation`.

   Dropping `debugging` does not conflict, because no later commit changes `hello.code`.

3. Check the result of the first pass.

   ```bash
   git log --oneline --stat
   tail -n +1 *
   ```

   You should now have three commits on top of `Initial commit`: the feature, the documentation and the test. `private.secret` is gone, `hello.code` contains only `Hello World!`, and `hello.test` ends with a semicolon. The feature commit still contains `other.code`.

4. Second pass: split the feature commit.

   ```bash
   git rebase -i v0.0
   ```

   Change `pick` to `edit` on the feature commit (the first line), then save and close the editor. The rebase stops at that commit. Then run:

   ```bash
   git reset HEAD^                 # undo the commit and keep its files as untracked/unstaged
   git status -s                   # ?? hello.code  ?? other.code
   git add hello.code
   git commit -m "Add Hello World feature"
   git add other.code
   git commit -m "Add unrelated stuff"
   git rebase --continue
   ```

5. Admire the result.

   ```bash
   git log --oneline --stat
   ```

   Expected shape, newest first: `Test for feature hello world`, then `Add Hello World documentation`, `Add unrelated stuff`, `Add Hello World feature` and `Initial commit (tag: v0.0)`. Each commit changes exactly one file.

6. If something goes wrong:

   ```bash
   git rebase --abort              # while the rebase is still running
   git reset --hard ORIG_HEAD      # right after a finished rebase
   git reflog                      # find any earlier state and reset --hard to it
   ```

</details>

## Real-world use

- Before you open a pull request, clean up your "WIP", "fix typo" and "debugging" commits so that reviewers see a small number of logical commits, each with a clear message.
- Split commits that mix unrelated changes, so that each one can be reviewed, reverted or cherry-picked on its own.
- **Safety:**
  - Only rewrite commits that have not been pushed to a shared branch. On your own feature branch, update the remote with `git push --force-with-lease`.
  - If a secret was **ever pushed**, rewriting history is not enough. Revoke or rotate the secret, because other people (and the server) may already have it.
