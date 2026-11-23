# Learn: Bisect

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Binary search through history.** Bisect cuts the suspect range in half on every step, so about 100 commits take only around 7 tests (log2 of 100) instead of 100.
- **Good and bad are boundaries.** You only need one known-good commit (here the tag `initial-commit`) and one known-bad commit (the tip of `master`). Git assumes the bug was introduced once somewhere in between.
- **Detached HEAD during bisect.** Bisect checks out commits directly instead of branches. That is expected. `git bisect reset` brings you back to `master`.
- **Exit codes drive automation.** `git bisect run` only looks at the exit code of the command, so any script, test or build command can be turned into an automatic bug hunter.
- **Bisect refs.** While bisecting, git stores your answers as refs such as `refs/bisect/bad`. The verify script reads that ref to check your result.

## Commands

### `git bisect start`

Starts a bisect session. Git remembers where you were so it can bring you back later. You can pass the bad and good commits right away.

```bash
git bisect start <bad> <good>
git bisect start HEAD initial-commit
```

### `git bisect bad`

Marks a commit (by default the one currently checked out) as broken.

```bash
git bisect bad <ref>
git bisect bad
```

### `git bisect good <ref>`

Marks a commit as working. After you have marked one good and one bad commit, git checks out a commit halfway between them, in **detached HEAD** state.

```bash
git bisect good
git bisect good initial-commit
```

### `git bisect run <cmd>`

Runs a command automatically on each step. Exit code 0 means good, 1 to 127 (except 125) means bad, and 125 means "skip this commit". Git keeps halving the range until it prints `<hash> is the first bad commit`.

```bash
git bisect run ./test.sh
```

### `git bisect skip`

Use this when the current commit cannot be tested (for example, it does not build). Git picks a nearby commit instead.

### `git bisect log` / `git bisect visualize`

`log` shows the good/bad decisions so far. `visualize` (or `view`) shows the commits that are still suspects.

### `git bisect reset`

Ends the session and checks out the branch you started from. It also deletes the `refs/bisect/*` refs, so run `verify.sh` **before** resetting.

```bash
git bisect reset <ref>
```

### `git tag`

Lists tags. A tag is a fixed name for a commit. Here `initial-commit` marks the first (good) commit.

```bash
git tag
git show initial-commit
```

### `./test.sh`

The project's test script, not a git command. It exits with 0 when it passes and 1 when it fails, which is exactly what `git bisect run` needs.

## Real-world use

- Finding which commit introduced a regression ("it worked in v1.2, it is broken now") in a long history, especially when combined with an automated test via `git bisect run`.
- Tagging releases and known-good points makes bisecting much easier later.
- Tip: make the test script small and quick, and use exit code 125 (`git bisect skip`) for commits that cannot be built, so they do not mislead the search.
