# Hints: the staging area

1. In `git status`, a file that is listed under **both** `Changes to be
   committed` and `Changes not staged for commit`.
2. The `Untracked files:` section.
3. `git diff --staged --name-only`. (`--cached` is the same as `--staged`.)
4. `git status -s`: left letter = staged, right letter = not staged.
5. `git restore --staged config.ini`. It changes only the staging area.
6. `git add README.md`
7. `git commit -m "..."`, **without** `-a`: `-a` would stage the TAX
   change too. Check first with `git diff --staged`.
8. `git restore app.py` copies the staged (= committed) version back over
   the file. The change is gone for good.
9. `git add -p calc.py` shows one hunk at a time. `y` stages it, `n`
   skips it, `?` explains the other keys. Check with `git diff --staged`
   before you commit.
10. `git add -p` again, this time `y` only for `power`. Then
    `git restore calc.py` (or `git restore -p calc.py`) drops the rest.
11. `git restore --staged notes.log`, then `git commit`.
