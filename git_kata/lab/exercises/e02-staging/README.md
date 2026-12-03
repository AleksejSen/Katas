# The staging area: status, add, restore, add -p

**Scenario:** you open the shop repository after a long day. There are
changes everywhere: some staged, some not, a file with a fix, a debug
print and a new feature all mixed together, and files git has never seen.
Sort it out into clean commits.

Practice repository: `~/practice/e02/shop/`
Answers: `~/answers/e02/qN`

Start with `git status`, `git diff` and `git diff --staged`. Do tasks 1-4
**before** you change anything.

---

## Tasks

1. One file is staged **and** has more changes on top that are not
   staged. Write its name into `q1`.
2. Write the names of the untracked files into `q2`, one per line.
3. Write the names of the staged files into `q3`, one per line. There is
   a `git diff` option that prints only names.
4. `git status -s` prints two letters in front of every file. Write the
   two letters in front of `app.py` into `q4`.
5. The port change in `config.ini` is not ready. **Unstage** it, but keep
   the change in the file.
6. Stage the change to `README.md`.
7. Commit what is staged now, with the message `Update README and app`.
   The commit must contain the **staged** version of `app.py` (the new
   `PRICE`), not the `TAX` change that was never staged.
8. Throw away the `TAX` change still in `app.py`, so the file is the
   same as in the last commit.
9. `calc.py` has three separate changes: a fix in `divide`, a debug
   `print` in `multiply` and a new function `power`. Stage **only** the
   `divide` fix and commit it: `Fix division by zero`.
10. Commit **only** `power` as `Add power function`. Then get rid of the
    debug print, so `calc.py` has no changes left.
11. Run `git add .` (yes, everything). Oops: `notes.log` is private and
    must not be committed. Unstage only that file, then commit the rest:
    `Add new.txt and config`.

At the end, `git status -s` must show only `?? notes.log`.

Check your work with `kata check e2`.
