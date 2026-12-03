# Lost work

**Scenario:** you wanted a tidy repository before the weekend, so you
ran some cleanup commands, a bit too fast. Now `git log` ends at
chapter 1, the branch with the alternative ending is gone, and so are
the character notes you had stashed. None of it was pushed.

Repository: `~/practice/02/novel/` (remote `origin` = `~/practice/02/server.git`)

What you lost:

- two commits on `main`: `Write chapter 2` and `Write chapter 3`
  (gone after a `git reset --hard origin/main`);
- the branch `alt-ending` with one commit (deleted with `git branch -D`);
- a stash called `character notes` with a new file `notes.txt` (dropped
  with `git stash drop`).

## What must be true at the end

1. `main` has chapters 2 and 3 again (exactly the old commits), and is
   pushed.
2. The branch `alt-ending` exists again and points to its old commit.
3. A branch `rescued-notes` has `notes.txt` committed, with exactly the
   stashed content.
4. You are on `main` with a clean working tree.

Check with `kata check 2`.
