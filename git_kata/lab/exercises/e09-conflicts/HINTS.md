# Hints: merge conflicts

1. `git config --global merge.conflictStyle zdiff3`
2. With zdiff3 a conflict looks like:
   `<<<<<<< HEAD` / your side / `||||||| BASE` / the original /
   `=======` / their side / `>>>>>>> feature/welcome`.
3. The first marker line.
4. Edit the file: replace the whole block from `<<<<<<<` to `>>>>>>>`
   with the line you want. Then `git add greeting.txt` and `git commit`
   (the editor shows the default message; save and quit), or
   `git merge --continue`.
5. `git checkout --theirs deps.lock` and `git checkout --ours settings.ini`
   (or `git restore --theirs` / `--ours`), then `git add` both and commit.
   In a merge, *ours* is the branch you are on, *theirs* the one you merge.
6. Look at both sides with `git diff`. In `merge`, the comparison must use
   `key(...)` **and** respect `reverse`; both functions need both
   parameters, and the recursive calls must pass both on. Run
   `python3 test_sort.py`, and try `merge_sort(['ccc','a','bb'], key=len,
   reverse=True)` in `python3`.
7. `git status | grep old_api > ~/answers/e09/q7`
8. `git rm old_api.py` resolves the conflict as "deleted". `api.py`
   merged cleanly and is already staged. Then `git commit`.
