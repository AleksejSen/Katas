# Ignoring and cleaning: .gitignore, exclude, rm --cached, clean

**Scenario:** `git status` in the website project is a wall of noise:
build output, dependencies, logs, temp files, a secret, editor swap files.
Teach git what to ignore, stop tracking a file that was committed by
mistake, and clean up the junk.

Practice repository: `~/practice/e04/site/`
Answers: `~/answers/e04/qN`

---

## Tasks

1. Create a `.gitignore` so that git ignores: the folders `build/` and
   `node_modules/`, every `*.log` file in any folder, every `*.tmp` file
   in any folder, and `.env`. Commit it as `Add .gitignore`.
2. `important.log` is part of the documentation. Change `.gitignore` so
   that this one log is **not** ignored, and commit both as
   `Track important.log`.
3. `debug.log` was committed before `.gitignore` existed, and git keeps
   tracking it although it matches `*.log`. Stop tracking it, but keep
   the file on disk. Commit: `Stop tracking debug.log`.
4. There are two files called `TODO`: one at the top (private) and
   `src/TODO` (shared). Ignore **only** the top one, and commit the
   `.gitignore` change together with `src/TODO`:
   `Ignore TODO at the top only`.
5. `docs/draft.md` is your personal file. Ignore it **only in your
   clone**, without changing `.gitignore` (which everybody shares).
6. Vim leaves swap files like `.index.html.swp`. Ignore `*.swp` in
   **all** your repositories with a global excludes file, not in this
   repository's `.gitignore`.
7. Ask git which rule ignores `logs/error.log`, and save the output in
   `q7`.
8. Save what `git clean -n -d` would remove in `q8`. (`-n` only shows,
   it deletes nothing.)
9. Now really delete those untracked files and folders.
10. Delete the ignored `build/` and `node_modules/` folders with one
    `git clean` command, and nothing else: `.env`, the logs and your draft
    must stay.
11. Which `git clean` option removes **only** ignored files? Write it
    into `q11` (e.g. `-q`).

At the end, `git status` must show nothing at all.

Check your work with `kata check e4`.
