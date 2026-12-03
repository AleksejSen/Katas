# Stash: put work aside and get it back

**Scenario:** you are in the middle of something when an urgent bug comes
in. You don't want to commit half-done work, and you can't switch
branches with it lying around. `git stash` saves your uncommitted
changes and gives you a clean working directory; later you bring them
back.

Practice repositories: `~/practice/e13/{work,multi,branch,partial}/`
Answers: `~/answers/e13/qN`

---

## Tasks

**work/**: you are on `feature/login` with uncommitted work: `app.py`
changed, `config.ini` changed **and staged**, and a new file `notes.txt`.

1. Put **all** of it aside, the untracked `notes.txt` too, with the
   message `half-done login`. `git status` must be clean.
2. Switch to `main`, set `LIMIT = 100` in `bug.py` (the whole line is
   just that) and commit it as `Fix urgent bug`.
3. Go back to `feature/login` and bring your work back **exactly** as it
   was: `config.ini` staged again, `app.py` changed but not staged,
   `notes.txt` untracked. The stash list must be empty afterwards.

**multi/**: there are three stashes already. `git stash list`.

4. Which `stash@{N}` is `experiment colors`? Write it into `q4` (like
   `stash@{7}`).
5. Apply `experiment colors` to the working directory but **keep** it in
   the list. Then delete the stash `old junk`.
6. Save the names of the files changed in the stash `bigger font` in `q6`.

**branch/**: the stash `new greeting` was made before `main` changed the
same line, so `git stash pop` would conflict.

7. Turn the stash into a new branch `fix-from-stash` that starts at the
   commit the stash was made from, with the stashed change applied. The
   stash must be gone afterwards.

**partial/**: `a.py` and `b.py` are both changed.

8. Stash **only** `b.py`. `a.py` stays changed.

Check your work with `kata check e13`.
