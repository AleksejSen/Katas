# Branches: create, switch, rename, delete, detached HEAD

**Scenario:** a project with a few branches, some finished, some
abandoned. Find out where you are, start new work on new branches, tidy
up the old ones, and try something on an old release without a branch
(detached HEAD), then keep it after all.

Practice repository: `~/practice/e07/proj/`
Answers: `~/answers/e07/qN`

`git log --oneline --graph --all` (or your `git lg` alias from e00)
shows every branch. Run it after each step.

---

## Tasks

**Look around first.**

1. Which branch are you on? Write its name into `q1`.
2. Which branches are already **merged** into `main`? Save the list in
   `q2` (the output of the right `git branch` command is fine).
3. How many commits does `feature/login` have that `main` does not?

**New branches.**

4. Create a branch `feature/search` from `main`, switch to it, and
   commit a new file `search.py` (any content) as `Add search`.
5. Create a branch `hotfix` that points to the commit `Release 1.0`,
   **without** switching to it.
6. Rename `feature/login` to `feature/auth`.

**Tidy up.**

7. Delete `bugfix`. It is merged, so the safe delete works.
8. `spike` is not merged; git will refuse the safe delete. Save the hash
   of its last commit in `q8` first, so it could be brought back.
9. Delete `spike` anyway.

**Detached HEAD.**

10. Check out the commit `Release 1.0` itself (not a branch). Save the
    first line of `git status` in `q10`.
11. Make a commit there, `Experiment on 1.0` (change anything). It is on
    no branch, so it would get lost when you switch away. Keep it: create
    a branch `experiment-1.0` that points to it.
12. Switch back to `main`.

At the end the branches are exactly `experiment-1.0`, `feature/auth`,
`feature/search`, `hotfix` and `main`, and `main` has not moved.

Check your work with `kata check e7`.
