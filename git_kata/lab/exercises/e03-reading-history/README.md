# Reading git: status, diff, log, show, blame

**Scenario:** you join a project. Before you change anything, find out
what is going on: what has been changed but not committed yet, who did
what, and when a line was written. This exercise is only about
**reading**, so don't commit, stage or restore anything.

Practice repository: `~/practice/e03/app/`
Answers: `~/answers/e03/qN`. Most answers are a name or a number. A few
are the output of a command, which you can save with `> ~/answers/e03/qN`.

---

## Tasks

**The uncommitted changes.** Use `git status`, `git diff`, `git diff --staged`.

1. One file was renamed (and the rename is staged). Write `OLD -> NEW`
   into `q1`, the way `git status` shows it.
2. In one file, only the **file mode** changed, not the content. Which
   file?
3. Which changed file is **binary**?
4. One file has only **whitespace** changes (spaces added). Which one?
   There is a `git diff` option that ignores whitespace.
5. In `README.md` one word was replaced. Write the old word and the new
   word, separated by a space, into `q5` (e.g. `big huge`).
6. Look at the hunk header of the change in `server.py`. At which line
   does the hunk start in the **new** version of the file? Write the
   number.

**The history.** Use `git log`, `git show`, `git shortlog`, `git blame`.

7. Which author made the most commits? Write the name as git shows it.
8. Which commit **introduced** the name `TIMEOUT` into the code? Save its
   hash (7 or more characters).
9. Save the subjects of all commits that changed anything in `config/`,
   newest first, one per line.
10. Save the content of `settings.ini` **as it was** in the commit
    `Add deploy script`.
11. Who last changed the line `return ""` in `server.py`?
12. How many commits have `fix` in their message, in any case?
13. Save the names of the files that changed between the commit
    `Add logo` and the last commit, one per line.
14. How many commits did Grace make?

At the end the repository must be exactly as `kata start` left it.

Check your work with `kata check e3`.
