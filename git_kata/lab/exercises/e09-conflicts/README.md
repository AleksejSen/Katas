# Merge conflicts: reading markers, ours/theirs, real code, deleted files

**Scenario:** four merges that git cannot finish on its own. In each one,
both sides changed the same thing. Read what git shows you, decide what
the result must be, and finish the merge.

Practice repositories: `~/practice/e09/{simple,lockfile,code,delete}/`
Answers: `~/answers/e09/qN`

In every repository: `git switch main` (you are already there), then
`git merge feature/...`. When it stops, `git status` tells you which
files conflict.

---

## Tasks

1. Set your global `merge.conflictStyle` to `zdiff3`, so conflicts also
   show the **original** text from before both changes.

**simple/**: merge `feature/welcome`.

2. Open `greeting.txt`. Between `|||||||` and `=======` is the line as it
   was **before** either side changed it. Write that line into `q2`.
3. Which label does git print after `<<<<<<<`? Write it into `q3`.
4. Resolve: `main` added punctuation, `feature/welcome` added a welcome.
   Keep both: the first line must be exactly `Hello, world! And welcome.`
   (the rest of the file unchanged). Finish the merge with git's default
   message.

**lockfile/**: merge `feature/deps`. Both files conflict.

5. For `deps.lock` take `feature/deps`' version (the upgrade), for
   `settings.ini` take `main`'s version. Use the git options that pick a
   whole side, don't edit by hand. Finish the merge.

**code/**: merge `feature/reverse`.

6. `main` taught `merge_sort` a `key=` argument, `feature/reverse` a
   `reverse=` argument, and both changed the same lines. The result must
   support **both**: `merge_sort(items, key=len, reverse=True)`. Resolve
   `mergesort.py` so that `python3 test_sort.py` still passes, and so do
   the checker's own tests for `key` and `reverse`. Finish the merge.

**delete/**: merge `feature/fix`.

7. `main` deleted `old_api.py`, and `feature/fix` changed it. Save the
   line of `git status` that describes `old_api.py` in `q7`.
8. Keep `old_api.py` deleted, but keep the fix to `api.py`. Finish the
   merge.

Check your work with `kata check e9`.
