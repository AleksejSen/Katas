# Hints: the big merge

- `git merge release/2.0`, then `git status`: some files are `UU` (both
  modified), one is `DU` (deleted by us), and one rename went through on
  its own.
- Look at `app/helpers.py` before anything else: git followed the
  rename and applied main's fix to the new file. Nothing to do there.
- `git diff` shows only the conflicting parts.
- For each `UU` file: write the version that satisfies the requirement,
  remove all markers, `git add` it.
- `git rm app/legacy.py` resolves the delete conflict as "deleted".
- Test before committing:
  `python3 -B -c 'from app.main import run; print(run())'`.
- `git commit` (the merge message is prepared).
