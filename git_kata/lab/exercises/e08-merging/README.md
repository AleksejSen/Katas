# Merging: fast-forward, three-way, --no-ff, --squash, abort, undo

**Scenario:** branches are done and need to go back into `main`. Each
small repository shows a different kind of merge. Watch `git log
--oneline --graph --all` before and after every merge: the shape of the
history is the point of this exercise.

Practice repositories: `~/practice/e08/{ff,three,noff,diverged,squash,abort,undo}/`
Answers: `~/answers/e08/qN`

Always merge **into** the branch you are on: `git switch main`, then
`git merge OTHER`.

---

## Tasks

**ff/**: `feature/a` is simply ahead of `main`.

1. Merge `feature/a` into `main`.
2. Git printed one word that tells you what kind of merge this was.
   Write it into `q2`.

**three/**: `main` and `feature/b` have both moved on since they split.

3. Merge `feature/b` into `main`. Keep git's default message (in the
   editor, just save and quit).
4. How many parents does the new merge commit have?
5. Save `main`'s **own** history in `q5`: the subjects, newest first,
   following only the first parent of each merge (so the `feature/b`
   commits are not listed).

**noff/**: `feature/c` is ahead of `main`, so a fast-forward is possible.

6. Merge it anyway **with a merge commit**, so the history shows that
   these commits were a feature branch.

**diverged/**

7. Try to merge `feature/d` into `main` but **only if a fast-forward is
   possible**. It is not; save the error line in `q7`. `main` must not
   change.

**squash/**: `feature/e` has three messy commits.

8. Bring all of `feature/e`'s changes into `main` as **one ordinary
   commit** (not a merge commit) called `Add feature e`. Then delete
   `feature/e`. (Git will want the force delete: why?)

**Tidy up.**

9. Delete `feature/a` (in ff/), `feature/b` (in three/) and `feature/c`
   (in noff/). They are merged, so the safe delete works.

**abort/**

10. Merge `feature/x` into `main`. It will conflict (conflicts are
    exercise e09). Save the `CONFLICT` line git prints in `q10`, then
    **cancel** the merge so that `main` is exactly as before.

**undo/**

11. The last commit on `main` is a merge of `oops` that should not have
    happened (it is not pushed). Undo the merge completely.

Check your work with `kata check e8`.
