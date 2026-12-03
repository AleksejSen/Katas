# Learn: preparing a branch for review

Reviewers read history. A good pull request is a few commits, each one
a complete, sensible step with a clear message, on top of the current
main branch.

## Three ways to get there

| Way | When | Exercise |
|-----|------|----------|
| `git rebase -i main` with fixup/squash/reword/reorder | the commits are almost right; keep some, fold others | e11 |
| `git reset main` (mixed), then commit in pieces | the history is a mess; just rebuild it from the final result | e05 |
| `git merge --squash` on main | the whole branch should become **one** commit | e08 |

`git reset main` needs care: it only makes sense when the branch
contains everything from main (rebase first). Otherwise the files from
main's newer commits look like deletions.

## Check that the result is the same

The cleanup must not change the final code:

```bash
git diff main --stat               # before and after: identical
git diff ORIG_HEAD HEAD            # empty when only history changed
git range-diff main OLD_TIP NEW_TIP   # compare the old and new commit lists
```

Save the old tip first (`git branch backup`) or find it in the reflog.

## Pushing rewritten history

The branch is already on the server, so a plain push is rejected.

```bash
git push --force-with-lease
```

`--force-with-lease` only overwrites if the server still has what you
last saw, so it can't destroy a teammate's push you didn't know about.
Only do this on **your own** branches. Never rewrite `main`.

## Keeping branches clean from the start

- Commit fixes as fixups: `git commit --fixup=HASH`, later
  `git rebase -i --autosquash main` (e11).
- Update from main with `git rebase main` (or `git pull --rebase`)
  rather than merging main into your branch.
