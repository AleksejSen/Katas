# Rebase Exec

## Setup

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## Task

Doing local development we've created a bunch of commits. We would like to deliver them all to master. We would also like all commits to pass our tests.

Our test suite is contained in `test.sh`. We can use `git rebase --exec` to run the test suite for all commits. We have tagged the first commit in our history with `initial-commit`.

1. Run the test script using `./test.sh` to see the most recent commit succeed
1. Use `git rebase -i --exec ./test.sh initial-commit` to run the test script on all commits. You will be shown the plan, you do not need to change anything.
1. The tests will run, and fail on a single commit. The tests fail because the test script changes. So you need to fix it
1. Change the following strings in `test.sh`
    - `One test failed` to `all tests pass`
    - `exit 1` to `exit 0`
1. Stage `test.sh` and use `git commit --amend` to fix the broken commit
1. Run `git rebase --continue` to execute the test suite on the remaining commits
1. You may run `verify.sh` (or `verify.ps1` in PowerShell) to verify your solution

## Commands explained

| Command | Important flags / variants | What it does |
| --- | --- | --- |
| `./test.sh` | – | Runs the kata's "test suite". It prints the short sha of `HEAD` and exits with `0` (pass) or `1` (fail). Git only cares about the exit code. |
| `git log` | `--oneline`, `--graph`, `-p` | Shows the commit history. `-p` also shows the patch (diff) each commit introduced, e.g. `git log -p -- test.sh` shows every change to `test.sh`. |
| `git tag` | `git tag <name> [<commit>]` | Creates a fixed, human-readable name for a commit. Setup created `initial-commit`, so you can write `initial-commit` instead of a sha. |
| `git rebase -i <upstream>` | `-i` / `--interactive` | Replays every commit after `<upstream>` one by one, following a "todo list" you can edit (`pick`, `reword`, `edit`, `squash`, `fixup`, `drop`, `exec`). Rewrites history: replayed commits get new shas. |
| `git rebase --exec <cmd>` | `-x <cmd>`, combine with `-i` | Inserts an `exec <cmd>` line after every `pick` in the todo list. If the command exits non-zero, the rebase **stops** right after that commit so you can fix it. Example: `git rebase -i --exec ./test.sh initial-commit`. |
| `git add` | `git add <file>` | Stages the current content of a file (copies it from the working directory into the staging area/index). |
| `git commit --amend` | `--no-edit` keeps the message | Replaces the current `HEAD` commit with a new one containing what is staged. The old commit is not modified, a new commit (new sha) takes its place. |
| `git rebase --continue` | – | Resumes a stopped rebase and continues with the rest of the todo list. |
| `git rebase --abort` | – | Gives up and puts the branch back exactly where it was before the rebase started. |
| `git status` | – | During a rebase it shows "interactive rebase in progress", the last commands done and the next ones to run. |

## Concepts

- **Rebase replays commits.** `git rebase` takes a list of commits, and re-applies them one at a time on top of a base. Each re-applied commit is a *new* commit with a new sha, even if its content is unchanged.
- **The todo list.** Interactive rebase (`-i`) shows a plan in your editor. Every line is an instruction (`pick <sha> <msg>`, `exec <command>`, ...). `--exec` simply adds `exec` lines for you.
- **Exit codes drive the rebase.** A script that exits `0` means success; any non-zero exit code makes the rebase pause. This is how you can check that *every* commit builds and passes tests, not just the last one.
- **Stopping mid-rebase.** When the rebase stops, `HEAD` points at the commit that was just replayed (it is a detached `HEAD`, not on `master`). Anything you do now, such as `git commit --amend`, changes that point in history.
- **Amending rewrites a commit.** `git commit --amend` creates a replacement commit. Because the rebase continues on top of it, all later commits are rewritten too.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

1. Set up and look at the history. Setup created 7 commits on `master`: `Initial commit` (tagged `initial-commit`), then `1` to `6`.

    ```bash
    source setup.sh
    git log --oneline --decorate
    ```

    You should see `6` at the top and `Initial commit (tag: initial-commit)` at the bottom.

2. Run the tests on the latest commit.

    ```bash
    ./test.sh
    ```

    It prints `Running tests on commit <sha>` and `all tests pass`. The latest commit looks fine, but what about the older ones?

3. (Optional) Find out which commits change the test script.

    ```bash
    git log --oneline -p -- test.sh
    ```

    Commit `3` changed it to print `One failing test` and `exit 1`, and commit `5` changed it back.

4. Run the test suite on every commit with an interactive rebase.

    ```bash
    git rebase -i --exec ./test.sh initial-commit
    ```

    Your editor shows a plan with `pick` lines for commits `1`–`6`, each followed by `exec ./test.sh`. Save and close the editor without changing anything. The tests pass for `1` and `2`, then the rebase stops after commit `3` with `One failing test` and `warning: execution failed: ./test.sh`.

5. Check where you are.

    ```bash
    git status
    git log --oneline -1
    ```

    Status says "interactive rebase in progress", and `HEAD` is commit `3`.

6. Fix the test script. Note: the text in the file is `One failing test` (not `One test failed` as written in the task). Edit `test.sh` in your editor, or use `sed`:

    ```bash
    sed -i 's/One failing test/all tests pass/; s/exit 1/exit 0/' test.sh   # on macOS: sed -i '' '...'
    ./test.sh
    ```

    The test should now pass.

7. Stage the fix and amend commit `3`.

    ```bash
    git add test.sh
    git commit --amend --no-edit
    ```

8. Continue the rebase.

    ```bash
    git rebase --continue
    ```

    Git replays `4`, `5` and `6` and runs the tests after each one. All pass, and you get `Successfully rebased and updated refs/heads/master.` Commit `5` no longer changes `test.sh`, because the test script already has the passing content.

9. Verify.

    ```bash
    git log --oneline       # commits 3–6 have new shas, 1 and 2 are unchanged
    git log -p master | grep "exit 1"   # no output: the broken version is gone
    cd .. && ./verify.sh
    ```

</details>

## Real-world use

- Before you open a pull request, run `git rebase -i --exec "make test" origin/master` (or your project's test command) to check that every commit builds and passes tests. That makes `git bisect` and reverting single commits much easier later.
- `--exec` works with any command, for example a linter or formatter: `git rebase -x "npm run lint" main`.
- Safety: rebasing and amending rewrite history. Only do it on commits that you have not shared yet. If you must update a branch you already pushed, use `git push --force-with-lease`, never plain `--force`. If something goes wrong, `git rebase --abort` (during the rebase) or `git reflog` (afterwards) gets you back.
