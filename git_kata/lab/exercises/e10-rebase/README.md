# Rebase: replaying commits on a new base

**Scenario:** your feature branches started from an old `main`. Instead
of merging (which adds merge commits), replay your commits on top of the
current `main`, so the history stays one straight line. Then deal with a
rebase that conflicts, and move a branch that was started from the wrong
place.

Practice repositories: `~/practice/e10/{basic,conflict,onto}/`
Answers: `~/answers/e10/qN`

Run `git log --oneline --graph --all` before and after each rebase.

---

## Tasks

**basic/**

1. Save the hash of `feature/a` in `q1` before you rebase.
2. Rebase `feature/a` onto `main`.
3. Bring `feature/a` into `main` as a **fast-forward** (no merge commit),
   then delete `feature/a`.

**conflict/**

4. Rebase `feature/c` onto `main`. The first commit conflicts in
   `config.yml`. Look at the markers: which commit is named after
   `>>>>>>>`? Save that line in `q4`.
5. Resolve it: keep `main`'s `timeout: 30` **and** add feature/c's
   `retries: 3` (on the line after timeout). Continue the rebase until it
   is done. `main` itself stays where it is (no merge in this task).

**onto/**

6. `feature/b` was started from `feature/a` by mistake. `feature/a` is an
   experiment that will never be merged. Move **only** `feature/b`'s own
   two commits onto `main`, so that `feature/b` no longer contains
   `Experiment A`.

7. Compare `git log` with your `q1`. Do rebased commits keep their
   hashes? Write `yes` or `no` into `q7`.

Check your work with `kata check e10`.
