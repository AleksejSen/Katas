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

## Commands explained

| Command | Useful variants | What it does |
| --- | --- | --- |
| `git bisect start` | `git bisect start <bad> <good>` | Starts a bisect session. Git remembers where you were so it can bring you back later. You can pass the bad and good commits right away. Example: `git bisect start HEAD initial-commit` |
| `git bisect bad` | `git bisect bad <ref>` | Marks a commit (by default the one currently checked out) as broken. Example: `git bisect bad` |
| `git bisect good <ref>` | `git bisect good` | Marks a commit as working. After you have marked one good and one bad commit, git checks out a commit halfway between them, in **detached HEAD** state. Example: `git bisect good initial-commit` |
| `git bisect run <cmd>` | `git bisect run ./test.sh` | Runs a command automatically on each step. Exit code 0 means good, 1 to 127 (except 125) means bad, and 125 means "skip this commit". Git keeps halving the range until it prints `<hash> is the first bad commit`. |
| `git bisect skip` | | Use this when the current commit cannot be tested (for example, it does not build). Git picks a nearby commit instead. |
| `git bisect log` / `git bisect visualize` | | `log` shows the good/bad decisions so far. `visualize` (or `view`) shows the commits that are still suspects. |
| `git bisect reset` | `git bisect reset <ref>` | Ends the session and checks out the branch you started from. It also deletes the `refs/bisect/*` refs, so run `verify.sh` **before** resetting. |
| `git tag` | `git tag`, `git show initial-commit` | Lists tags. A tag is a fixed name for a commit. Here `initial-commit` marks the first (good) commit. |
| `./test.sh` | | The project's test script, not a git command. It exits with 0 when it passes and 1 when it fails, which is exactly what `git bisect run` needs. |

## Concepts

- **Binary search through history.** Bisect cuts the suspect range in half on every step, so about 100 commits take only around 7 tests (log2 of 100) instead of 100.
- **Good and bad are boundaries.** You only need one known-good commit (here the tag `initial-commit`) and one known-bad commit (the tip of `master`). Git assumes the bug was introduced once somewhere in between.
- **Detached HEAD during bisect.** Bisect checks out commits directly instead of branches. That is expected. `git bisect reset` brings you back to `master`.
- **Exit codes drive automation.** `git bisect run` only looks at the exit code of the command, so any script, test or build command can be turned into an automatic bug hunter.
- **Bisect refs.** While bisecting, git stores your answers as refs such as `refs/bisect/bad`. The verify script reads that ref to check your result.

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

## Real-world use

- Finding which commit introduced a regression ("it worked in v1.2, it is broken now") in a long history, especially when combined with an automated test via `git bisect run`.
- Tagging releases and known-good points makes bisecting much easier later.
- Tip: make the test script small and quick, and use exit code 125 (`git bisect skip`) for commits that cannot be built, so they do not mislead the search.
