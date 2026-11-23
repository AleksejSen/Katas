# Bisect

The master branch is broken, now I wish we used pretested integration. I have been gone some days on vacation and now when I'm back I realize that master is broken and has been broken for a while. All the pull requests have been working but everyone have been too busy to realize that the master build is failing.

I would like to know what commit introduced the test failure. But it seems that it's too hard to figure out by hand, the test is complicated and there are so many commits to go through and no one changed the test script.

Let's try to use `git bisect` to find what commit broke the build.

Luckily I added a tag `initial-commit` when the project started which we can use to start searching for the bug.

To get help on how to use bisect I can always run `git bisect --help`.

To run the tests I can execute the test script:
```
$ ./test.sh
```
## Setup:

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## Tasks

1. Use `git bisect` to locate the bad commit

## Verify

When I'm done I may test the solution with the verify script

```bash
$ cd ..
$ ./verify.sh # or .\verify.ps1` in PowerShell
```

## If I get stuck

I found this manual that I can use if I get stuck:

```
$ git bisect start
$ git bisect bad
$ git bisect good initial-commit
$ git bisect run './test.sh'
```

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

1. Confirm that `master` is broken and look at the history.

   ```bash
   ./test.sh                  # prints "test failed"
   git log --oneline | head   # commits named 100, 99, 98, ...
   git tag                    # initial-commit
   ```

2. Start bisecting and mark the boundaries.

   ```bash
   git bisect start
   git bisect bad                    # current master is bad
   git bisect good initial-commit    # the first commit was fine
   ```

   Git prints something like `Bisecting: 49 revisions left to test after this (roughly 6 steps)` and checks out a commit in the middle.

3. **Option A, manual:** run the test and tell git the result, over and over.

   ```bash
   ./test.sh
   git bisect good    # if it printed "test passed"
   git bisect bad     # if it printed "test failed"
   ```

   **Option B, automatic:** let git run the test for you.

   ```bash
   git bisect run ./test.sh
   ```

   Either way, git ends with a message saying the commit with message `22` is the first bad commit. (The test fails as soon as there are too many files in the repository, and file `22.txt` crosses that limit.)

4. Check your answer *before* resetting, while `refs/bisect/bad` still exists.

   ```bash
   cd ..
   ./verify.sh
   cd exercise
   ```

5. End the session and go back to `master`.

   ```bash
   git bisect reset
   git status    # On branch master
   ```

</details>

