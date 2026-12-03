# The big merge

**Scenario:** release 2.0 was prepared on `release/2.0` while bug fixes
went into `main` as 1.1. Now 2.0 has to be merged into `main`, and both
sides touched nearly everything: the config, the changelog, the imports.
On top of that, `release/2.0` renamed `utils.py` to `helpers.py` (while
`main` fixed a bug in it), and `main` deleted `legacy.py` (while the
release fixed something in it).

Repository: `~/practice/08/app/` (you are on `main`)

## What must be true at the end

`main` is a merge commit of `release/2.0` into `main` (nothing rebased,
no conflict markers, nothing left uncommitted), and:

1. `app/config.py`: the 2.0 values `VERSION = "2.0"` and
   `TIMEOUT = 30`, **plus** main's new `RETRIES = 3`.
2. `app/helpers.py` exists (not `utils.py`), with main's `slugify` bug
   fix (it handles extra spaces) **and** the release's new `shout()`.
3. `app/legacy.py` stays deleted, and nothing imports it.
4. `app/main.py` imports `slugify` from `app.helpers`, and
   `run()` returns `("hello-world", "2.0")`.
5. `CHANGES.md` lists the versions newest first: 2.0, then 1.1, then 1.0.

The checker runs tests on the merged code.

Check with `kata check 8`.
