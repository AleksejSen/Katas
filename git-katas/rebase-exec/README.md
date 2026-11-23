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

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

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

