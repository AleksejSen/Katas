# Learn: cherry-pick

`git cherry-pick COMMIT` takes the **changes** a commit made (its diff
against its parent) and applies them as a new commit on the branch you
are on. Use it to copy a fix to a release branch, or to rescue one
commit from a branch you won't merge.

---

## 1. Copying one commit

```
before:  A ← B ← C ← D ← E        develop     (C is a fix)
          ↖
           R                      release-1.x  ← you are here

git cherry-pick C

after:   A ← B ← C ← D ← E        develop
          ↖
           R ← C'                 release-1.x
```

```
$ git switch release-1.x
$ git cherry-pick -x af9119a
[release-1.x 07a00d5] Fix crash in parser
 Author: Ada Lovelace <ada@example.com>
 Date: Fri Mar 1 12:00:00 2024 +0000
 1 file changed, 2 insertions(+)
```

C' has the same changes, message, author and author date as C, but a
different parent, so a **different hash**. Git does not record that C'
is a copy, unless you ask for it with `-x`:

```
$ git log -1
commit 07a00d5d91e6f251e9836a9e117cebfb7fcb405f
Author: Ada Lovelace <ada@example.com>
Date:   Fri Mar 1 12:00:00 2024 +0000

    Fix crash in parser

    (cherry picked from commit af9119ad3c2110c42e013d61f1d8972e11770a7c)
```

Use `-x` when you copy from a public branch: anyone can then find the
original commit.

## 2. Several commits and ranges

```bash
git cherry-pick A B C          # in this order
git cherry-pick A..C           # the commits AFTER A, up to C (A itself is not included!)
git cherry-pick A~1..C         # A, B and C
git cherry-pick main~3..main   # the last three commits of main
```

The range works like `git log A..C`: "reachable from C, not from A".
That is why the start must be the parent of the first commit you want.

## 3. Options

| Option | Effect |
|--------|--------|
| `-x` | append "(cherry picked from commit ...)" |
| `-e` | edit the message before committing |
| `-n` / `--no-commit` | apply the changes to the index only; commit yourself |
| `-s` | add a `Signed-off-by:` line |
| `-m 1` | cherry-pick a **merge** commit, relative to its first parent |

`-n` combines several commits into one:

```bash
git cherry-pick -n FIX_A FIX_B
git commit -m "Backport fixes"
```

## 4. Conflicts

If the target branch differs around the changed lines, the cherry-pick
stops, as merges and rebases do:

```
$ git cherry-pick 27e06a9
Auto-merging app.cfg
CONFLICT (content): Merge conflict in app.cfg
error: could not apply 27e06a9... Raise timeout to 30
hint: After resolving the conflicts, mark them with
hint: "git add/rm <pathspec>", then run
hint: "git cherry-pick --continue".
```

```
<<<<<<< HEAD
timeout = 10
retries = 5
||||||| parent of 27e06a9 (Raise timeout to 30)
timeout = 10
retries = 1
verbose = no
=======
timeout = 30
retries = 1
verbose = no
>>>>>>> 27e06a9 (Raise timeout to 30)
```

The base section (zdiff3, e09) shows what the commit **changed**:
`timeout = 10` became `timeout = 30`. The other lines differ only
because the branches differ. So the right result keeps the branch as
it is and applies just that change: `timeout = 30`, `retries = 5`.

```bash
git add app.cfg
git cherry-pick --continue      # or --skip (drop this commit), --abort (cancel)
```

## 5. Which commits are already copied? `git cherry`

Hashes differ, but git can compare the **patches**:

```
$ git cherry -v release-1.x develop
+ 5d73443089c3a2b83b3f9964170f91554d51c271 Add feature X
- af9119ad3c2110c42e013d61f1d8972e11770a7c Fix crash in parser
+ 75781cae786ba3922a105c6e52f8171a42ad6698 Add feature Y
+ da06e09ec6ea3836709a7ca1463b619b2f1700f5 Fix typo in docs
```

For each commit on develop that is not on release-1.x: `-` means an
equivalent change is already on release-1.x, `+` means it is missing.

`git log --cherry-pick --oneline release-1.x...develop` shows the same
idea as a log, hiding the equivalent pairs. Rebase uses this too: when
you rebase onto a branch that already has a cherry-picked copy, the
duplicate is skipped.

## 6. When not to cherry-pick

Copies are separate commits. If you cherry-pick a fix and later
**merge** the whole branch, git sees the same change twice. Usually that
merges cleanly, but it clutters the history. For release branches the
common rules are:

- fix on the oldest branch that needs it and merge forward, or
- fix on the main branch and cherry-pick back (with `-x`).

Pick one per project. And for moving your own commits to another branch
(you committed on the wrong one), cherry-pick plus a reset works well;
challenge 01 is about that.

---

## Cheat sheet

| Task | Command |
|------|---------|
| copy a commit here | `git cherry-pick HASH` |
| ... and record the origin | `git cherry-pick -x HASH` |
| several | `git cherry-pick A B C` |
| a range, A included | `git cherry-pick A~1..C` |
| combine into one commit | `git cherry-pick -n A B && git commit` |
| after a conflict | `git add F && git cherry-pick --continue` |
| skip / cancel | `git cherry-pick --skip` / `--abort` |
| what is not copied yet | `git cherry -v TARGET SOURCE` (`+` = missing) |
