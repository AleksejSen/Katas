# Hints: interactive rebase

1. `git rebase -i HEAD~9` (or `--root`, or the hash of `Initial commit`).
   In the editor, reorder the lines (cut and paste them), and change
   `pick` to:
   - `fixup` (or `f`) on "fix typo", moved directly below "Add parser";
   - `fixup` on "Formatter: handle empty input", below "Add formatter";
   - `reword` (or `r`) on "Add formater docs": git asks for the new
     message after you save the plan;
   - `drop` (or delete the line) for "WIP";
   - and swap the two CLI lines.
   Save and close. If it stops, `git status` says why.
2. Edit `login.py`, then `git commit -a --fixup=HASH_OF_ADD_LOGIN`. The
   new commit is called `fixup! Add login`.
3. `git rebase -i --autosquash HASH_OF_INITIAL_COMMIT`. The fixup line is
   already in the right place in the plan: just save.
4. `git rebase --exec 'sh test.sh' --root`. When it stops,
   `git log -1 --format=%s` is the failing commit.
5. Fix `calc.py`, `git commit -a --amend --no-edit`, then
   `git rebase --continue`. It runs the test again and goes on.
6. Mark `Add a and b` with `edit`. When the rebase stops there:
   `git reset HEAD~1` undoes the commit but keeps the files, then commit
   `a.txt` and `b.txt` separately and `git rebase --continue`.
7. Look at the comment block git puts at the end of the plan.
