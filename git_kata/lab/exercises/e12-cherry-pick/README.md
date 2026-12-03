# Cherry-pick: copy single commits to another branch

**Scenario:** fixes were made on the development branch, but older
release branches need them too, without the new features. `git
cherry-pick` copies the changes of chosen commits onto the branch you
are on.

Practice repositories: `~/practice/e12/{pick,range,conflict,nocommit}/`
Answers: `~/answers/e12/qN`

---

## Tasks

**pick/**: you are on `release-1.x`. `develop` has four commits; two of
them are fixes.

1. Copy `Fix crash in parser` from `develop` onto `release-1.x`.
2. Then copy `Fix typo in docs`. For **both** copies, git must record in
   the message which commit they came from (redo task 1 if needed).
3. Ask git which commits of `develop` are still **not** on `release-1.x`
   (it recognises the copies even though their hashes differ). Save the
   lines starting with `+` in `q3`.

**range/**: you are on `main`.

4. Copy `Step 1`, `Step 2` and `Step 3` from `feature` onto `main` with
   **one** cherry-pick command. `Step 4` is not ready.

**conflict/**: you are on `release-2.x`.

5. Copy `Raise timeout to 30` from `main`. It conflicts, because
   `release-2.x` changed the next line. The result must be
   `timeout = 30` and `retries = 5` (and no `verbose` line, that option
   does not exist on 2.x). Finish the cherry-pick.

**nocommit/**: you are on `release-3.x`.

6. Bring `Fix A` and `Fix B` (but not `Add new thing`) onto
   `release-3.x` as **one** commit called `Backport fixes`.

Check your work with `kata check e12`.
