# Learn: reverting a merge, and bringing it back

## Reverting a merge

```bash
git revert -m 1 MERGE
```

A merge has two parents, so "undo the merge" needs a side to keep.
`-m 1` keeps the **first parent** (the branch you merged into, usually
main) and removes everything the other branch brought in. The result
is a new commit `Revert "Merge branch '...'"`.

## Why merging again doesn't bring it back

```
A ── B ────── M ── C ── R              main   (R = revert of M)
      \      /
       P1 ─ P2 ── F                    feature (F = the fix)
```

Git merges by history: P1 and P2 are **already in main** (through M).
Merging feature again only adds what's new: F. The revert R still
removes P1's and P2's changes, so main would get the fix without the
feature. Here it is even worse: F changes `payments.py`, which R
deleted, so the merge stops with a modify/delete conflict.

## The fix: revert the revert

```bash
git revert R                     # R' = re-applies everything M brought ("Reapply ...")
git merge feature                # now F arrives on top
```

```
A ── B ────── M ── C ── R ── R' ── M2     main
      \      /                    /
       P1 ─ P2 ─────────── F ────
```

Another option: if the feature was not merged before (or you can
rewrite the feature branch), rebase it so it has **new** commits
(`git rebase --no-ff`), and merge those. Reverting the revert is simpler
and keeps the history honest.

## Takeaways

- A revert undoes **content**, not **history**: git still thinks the
  commits are merged.
- Before merging a branch whose merge was reverted, revert the revert.
- `git log --oneline --graph` and `git log main..feature` show what a
  merge will really bring.
