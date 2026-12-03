# Bisect: find the commit that broke it

**Scenario:** something worked in an old release and is broken now, and
there are dozens of commits in between. `git bisect` finds the first bad
commit by binary search: you only test about log₂(N) commits (6 out of
50). You can test by hand, or let git run a test script for you.

Practice repositories: `~/practice/e17/{manual,auto}/`
Answers: `~/answers/e17/qN`

---

## Tasks

**manual/**: in release `v1.0` the logo was blue (`logo.txt` says
`color: blue`). Now it is red, and the commit messages give no clue.

1. Use `git bisect` with `v1.0` as good and the current `main` as bad.
   At each step, look at `logo.txt` and tell git `good` or `bad`. Save
   the hash of the first bad commit in `q1`.
2. Save that commit's subject in `q2`.
3. End the bisect, so you are back on `main`.

**auto/**: `test.sh` checks `multiply(3, 4) == 12`. It passed in `v2.0`
and fails now. One commit in between doesn't build at all; `test.sh`
exits with `125` there.

4. Let git do the whole search: `git bisect run` with `test.sh`. Save the
   hash of the first bad commit in `q4`.
5. Git had to skip one commit. Save its subject in `q5`.
6. End the bisect. Then undo the bad commit with `git revert` (default
   message), so that `test.sh` passes again.
7. Which exit status of the test script tells `git bisect run` to skip a
   commit? Write the number into `q7`.

Check your work with `kata check e17`.
