# Learn: bisect

"It worked in the last release, and now it doesn't." Somewhere between
a **good** commit and a **bad** one, a commit introduced the problem.
`git bisect` finds it by binary search: test the middle commit, throw
away the half that can't contain the culprit, repeat. 1000 commits take
about 10 tests.

---

## 1. Bisecting by hand

```
$ git bisect start main v1.0          # bad first, then good
Bisecting: 14 revisions left to test after this (roughly 4 steps)
[83adbb7fb15948093fb18181c4c936968485be97] Write backup docs
```

Git checks out a commit in the middle (detached HEAD, e07). Test it,
whatever "test" means: run the program, look at a file, run the tests.
Then tell git:

```bash
git bisect good          # the problem is not here
git bisect bad           # the problem is here
git bisect skip          # can't tell (doesn't build, unrelated breakage)
```

```
$ git bisect good
Bisecting: 7 revisions left to test after this (roughly 3 steps)
[4a258eafee915f4b6e6fa83f6a94af7fef5319e9] Write import docs
```

After a few steps:

```
aa0cafe3c480e30091e6a3e3f8851afba86c38bd is the first bad commit
commit aa0cafe3c480e30091e6a3e3f8851afba86c38bd
Author: Ada Lovelace <ada@example.com>

    Simplify multiply

 calc.py | 2 +-
```

The long form of the start is
`git bisect start`, `git bisect bad [COMMIT]`, `git bisect good COMMIT`.

**Always finish** with:

```bash
git bisect reset         # back to the branch you were on before
```

## 2. Letting git run the test: `bisect run`

If a command can tell good from bad by its exit status, git does all
the steps for you:

```bash
git bisect start main v2.0
git bisect run sh test.sh
git bisect reset
```

| Exit status | Means |
|-------------|-------|
| 0 | good |
| 1 to 127, except 125 | bad |
| 125 | skip: this commit can't be tested |
| 128 or more | stop the bisect (something is badly wrong) |

So a test script for bisect should exit 125 when it cannot judge a
commit, for example when the code doesn't even build:

```sh
#!/bin/sh
make || exit 125                 # doesn't build: skip, don't call it bad
./run-tests
```

Any command works, not just scripts:

```bash
git bisect run sh -c 'grep -q "color: blue" logo.txt'
git bisect run python3 -m pytest tests/test_calc.py -x -q
```

The test script must not be one of the files that changes in the
history you are searching, or it changes under you at every step. Copy
it outside the repository first if needed.

## 3. Watching and fixing a bisect

```bash
git bisect log            # what you answered so far
git bisect visualize      # the remaining candidates (= git log of them)
git bisect log > log.txt  # save it...
git bisect replay log.txt # ...and redo it after a wrong answer
```

```
$ git bisect log | grep '^#'
# bad: [bf0453aa...] Update changelog (50)
# good: [1e49e2d5...] Add calc
# good: [91beac00...] Update changelog (25)
# bad: [aa0cafe3...] Simplify multiply
# skip: [4b784a60...] Update changelog (31)
# good: [77a0d731...] Update changelog (34)
# first bad commit: [aa0cafe3...] Simplify multiply
```

If you answered wrong once, the result is wrong. Save the log, delete
the wrong line, `git bisect reset`, `git bisect replay log.txt`.

`refs/bisect/bad` points to the first bad commit at the end, handy in
scripts: `git rev-parse refs/bisect/bad`.

## 4. Other words than good and bad

When you're hunting for a change that isn't a bug ("when did this get
fast?"), good/bad gets confusing. Pick your own terms:

```bash
git bisect start --term-old=slow --term-new=fast
git bisect fast
git bisect slow
```

`old`/`new` are always available as synonyms for good/bad.

## 5. After you found it

- `git show HASH` to understand what it changed.
- If the commit is pushed: `git revert HASH` (e05).
- Small, focused commits make bisect precise: the culprit is one small
  change, not "Refactor everything".
- Every commit should build and pass tests (`git rebase --exec`, e11),
  or bisect has to skip a lot.

---

## Cheat sheet

| Task | Command |
|------|---------|
| start | `git bisect start BAD GOOD` |
| answer | `git bisect good` / `bad` / `skip` |
| automatic | `git bisect run CMD [ARGS]` |
| skip in a script | `exit 125` |
| where am I | `git bisect log`, `git bisect visualize` |
| redo after a mistake | `git bisect replay FILE` |
| the result | `git rev-parse refs/bisect/bad` |
| finish | `git bisect reset` |
| own terms | `git bisect start --term-old=X --term-new=Y` |
