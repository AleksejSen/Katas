# Learn: bad-commit

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Binary search**: each good/bad answer halves the range of suspect commits, so even 1000 commits take only about 10 tests.
- **Detached HEAD during bisect**: Git checks out individual commits, not branches; that is expected. `git bisect reset` brings you back to `master`.
- **Revert vs. reset**: `revert` adds an "undo" commit on top, which is safe on shared branches; `reset` would remove commits from history.
- **Commit-ish**: anything that resolves to a commit: a hash, a branch, a tag or a relative ref like `HEAD~4`.
- **Automation**: a test script with a meaningful exit code turns bisect into a fully automatic bug hunt with `git bisect run`.

## Commands

### `git bisect start`

Starts a binary-search session. Git remembers your current branch so it can return later.

```bash
git bisect start <bad> <good>
```

### `git bisect bad [<commit>]`

Marks a commit (default: the currently checked-out one) as containing the bug.

### `git bisect good [<commit-ish>]`

Marks a commit as bug-free. Once Git has one good and one bad commit, it checks out (detached `HEAD`) a commit in the middle for you to test.

```bash
git bisect good HEAD~4
```

### `git bisect run <cmd>`

Automates the search: runs `<cmd>` on each candidate; exit code 0 = good, 1-127 (except 125) = bad, 125 = skip.

```bash
git bisect run sh -c 'test ! -f badfile'
```

### `git bisect skip` / `git bisect log`

Skip a commit that cannot be tested / show the decisions made so far.

### `git bisect reset`

Ends the session and checks out the branch you started from.

### `git diff <commit-1> <commit-2>`

Shows changes between two commits. `git diff <bad>~1 <bad>` (or `git show <bad>`) shows exactly what the bad commit changed.

```bash
git show <commit>
```

### `git revert <commit>`

Creates a **new** commit that undoes the changes of `<commit>`. History is not rewritten. Without `--no-edit` it opens your editor for the message.

Variants: `--no-edit`

### `test ! -f badfile`

(Shell) exits 0 when `badfile` does **not** exist (good), 1 when it does (bad).

```bash
echo $?
```

## Real-world use

- Find which commit introduced a regression ("it worked in last month's release") by marking the release tag good and `HEAD` bad.
- Combine with a test command: `git bisect run npm test` or `git bisect run ./run-one-test.sh`.
- Safety tip: use `git revert` (not `reset`) to undo a commit that is already pushed, so teammates' history is not rewritten.
