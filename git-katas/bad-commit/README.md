# gitkatas

## Bad Commit

One of the commits on `master` introduced a bad file.
Find the commit and revert it using bisect.

## Setup:

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task

Use `git bisect` to find the "bad" commit and then use `git revert` to revert it. When running `git bisect`, you indicate if the "state" is "good" or "bad" until it finds the commit that introduced the change.

For this exercise, the version is bad if `badfile` exists.

1. Start `git bisect`.
2. Usually the HEAD is "bad", as it is in this exercise. Use `git bisect bad` to indicate it.
3. Usually some old version will be good. In this exercise, the start version is. Use `git bisect good <commit-ish>` to indicate it.
4. `git bisect` will then checkout various commits to find the bad commit. Continue indicating the state until it tells you the first bad commit. Keep track of this commit.
5. Run `git bisect reset` so we can work on the repository.
6. Use `git diff` to make sure that the bad commit only introduced `badfile`.
7. Use `git revert` to it.

If you have a script that can tell if the current source code is good or bad, you can bisect by issuing `git bisect run`.

## Useful commands

- `git bisect start`
- `git bisect bad`
- `git bisect good <commit-ish>`
- `git bisect good`
- `git bisect reset`
- `git diff <commit-ish-1> <commit-ish-2>`
- `git revert <commit-ish>`
- `git bisect run <cmd>`
- `test ! -f badfile` (or `gci . badfile` in PowerShell) to test the existence of a file
- `test ! -f badfile;echo $?` to output the result of the test to the console

## Commands explained

| Command | Important flags / variants | What it does |
|---|---|---|
| `git bisect start` | `git bisect start <bad> <good>` | Starts a binary-search session. Git remembers your current branch so it can return later. |
| `git bisect bad [<commit>]` | | Marks a commit (default: the currently checked-out one) as containing the bug. |
| `git bisect good [<commit-ish>]` | | Marks a commit as bug-free. Once Git has one good and one bad commit, it checks out (detached `HEAD`) a commit in the middle for you to test. Example: `git bisect good HEAD~4` |
| `git bisect run <cmd>` | | Automates the search: runs `<cmd>` on each candidate; exit code 0 = good, 1-127 (except 125) = bad, 125 = skip. Example: `git bisect run sh -c 'test ! -f badfile'` |
| `git bisect skip` / `git bisect log` | | Skip a commit that cannot be tested / show the decisions made so far. |
| `git bisect reset` | | Ends the session and checks out the branch you started from. |
| `git diff <commit-1> <commit-2>` | `git show <commit>` | Shows changes between two commits. `git diff <bad>~1 <bad>` (or `git show <bad>`) shows exactly what the bad commit changed. |
| `git revert <commit>` | `--no-edit` | Creates a **new** commit that undoes the changes of `<commit>`. History is not rewritten. Without `--no-edit` it opens your editor for the message. |
| `test ! -f badfile` | `echo $?` | (Shell) exits 0 when `badfile` does **not** exist (good), 1 when it does (bad). |

## Concepts

- **Binary search**: each good/bad answer halves the range of suspect commits, so even 1000 commits take only about 10 tests.
- **Detached HEAD during bisect**: Git checks out individual commits, not branches; that is expected. `git bisect reset` brings you back to `master`.
- **Revert vs. reset**: `revert` adds an "undo" commit on top, which is safe on shared branches; `reset` would remove commits from history.
- **Commit-ish**: anything that resolves to a commit: a hash, a branch, a tag or a relative ref like `HEAD~4`.
- **Automation**: a test script with a meaningful exit code turns bisect into a fully automatic bug hunt with `git bisect run`.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

Start inside `exercise/` after `source setup.sh`. `master` has five commits: "File1", "File2", "File3" (adds `badfile`), "File4", "File5". `HEAD` is "File5".

1. Look at the history and start bisecting:

   ```bash
   git log --oneline
   git bisect start
   git bisect bad                 # HEAD (File5) has badfile
   git bisect good HEAD~4         # File1 is good (or use its hash)
   ```

   Git checks out a commit in the middle and prints something like `Bisecting: 1 revision left to test after this (roughly 1 step)`.

2. Test each commit Git gives you and answer:

   ```bash
   ls                              # or: test ! -f badfile; echo $?
   git bisect bad                  # if badfile exists
   git bisect good                 # if it does not
   ```

   Repeat until Git prints `<hash> is the first bad commit` with the message "File3". Copy that hash.

   Automatic alternative (instead of answering by hand):

   ```bash
   git bisect run sh -c 'test ! -f badfile'
   ```

3. Leave bisect mode:

   ```bash
   git bisect reset                # back on master
   ```

4. Confirm what the bad commit did:

   ```bash
   git diff <bad-hash>~1 <bad-hash>
   # or
   git show --stat <bad-hash>
   ```

   Only `badfile` is added.

5. Revert it:

   ```bash
   git revert --no-edit <bad-hash>
   git log --oneline
   ls
   ```

   A new commit `Revert "File3"` appears on top of "File5", and `badfile` is gone while `file4` and `file5` remain.

</details>

## Real-world use

- Find which commit introduced a regression ("it worked in last month's release") by marking the release tag good and `HEAD` bad.
- Combine with a test command: `git bisect run npm test` or `git bisect run ./run-one-test.sh`.
- Safety tip: use `git revert` (not `reset`) to undo a commit that is already pushed, so teammates' history is not rewritten.
