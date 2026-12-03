# Split the big commit

**Scenario:** your last commit, `Big update`, does three unrelated
things: it fixes a crash in the parser, adds a `--verbose` option, and
reformats the README. A reviewer asks you to split it, so that the fix
could be cherry-picked to a release on its own. It is not pushed.

Repository: `~/practice/09/tool/`

Look first: `git show --stat HEAD`, `git show HEAD`.

## What must be true at the end

`Big update` is replaced by three commits, in this order, on top of the
unchanged `Initial commit`:

1. `Fix parser crash on empty input`: only the `if not text:` check in
   `parser.py`.
2. `Add --verbose flag`: the changes to `cli.py` **and** the new
   `describe()` function in `parser.py`.
3. `Reformat README`: only `README.md`.

The files at the end are exactly the same as after `Big update`. Nothing
uncommitted, nothing in progress.

Check with `kata check 9`.
