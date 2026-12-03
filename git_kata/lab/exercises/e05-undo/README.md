# Undoing things: reset --soft/--mixed/--hard, revert, restore --source

**Scenario:** five small repositories, five different mistakes. For each,
pick the right tool: move the branch back and keep the work (`reset`),
throw it away (`reset --hard`), undo a published commit with a new one
(`revert`), or fetch one file from the past (`restore --source`).

Practice repositories: `~/practice/e05/{soft,mixed,hard,revert,restore}/`
Answers: `~/answers/e05/qN`

Look at each repository with `git log --oneline` and `git status`
before and after.

---

## Tasks

1. **soft/**: the last three commits (`wip`, `wip 2`, `wip 3`) are one
   piece of work. Turn them into **one** commit called
   `Add search feature`, with exactly the same files as `wip 3`. Use
   `git reset`, not interactive rebase.
2. **mixed/**: the last commit `Add config and secrets` should never have
   included `secrets.txt`. Undo the commit, keeping both files on disk,
   then commit only `config.ini` as `Add config`. `secrets.txt` stays
   on disk, untracked.
3. **hard/**: before you destroy anything, save the hash of the current
   commit in `q3`, so you could get back (exercise e16 shows another way).
4. **hard/**: the last two commits are failed experiments, and the
   uncommitted changes (including the staged `junk.txt`) are rubbish too.
   Throw all of it away: `main` must point to `Add lives` and
   `git status` must be clean.
5. **revert/**: this history has been pushed and others work on it, so
   you must not rewrite it. The commit `Change rounding` (in the middle)
   broke the tests. Undo **its** changes with a new commit on top, using
   git's default message.
6. **restore/**: `prices.csv` was right in the commit `Add kiwi`; three
   later commits changed it for the worse. Bring back that version of
   `prices.csv` only (keep the newest `shop.py`) and commit it as
   `Restore old prices`.
7. Which reset mode moves the branch but keeps the changes **staged**?
   Write the mode's name into `q7` (e.g. `hard`).
8. Which mode does `git reset HEAD~1` use when you give none?
9. Which command is the safe way to undo a commit that is already pushed?

Check your work with `kata check e5`.
