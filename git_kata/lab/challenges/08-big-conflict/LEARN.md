# Learn: big merges

Big merges are many small decisions. Take them one file at a time, and
let git do what it can do on its own.

## 1. Get the overview

```bash
git merge release/2.0
git status --short
```

| Code | Means | Resolve with |
|------|-------|--------------|
| `UU` | both modified | edit, `git add` |
| `AA` | both added | edit, `git add` |
| `DU` | deleted by us, modified by them | `git rm` (keep deleted) or `git add` (keep theirs) |
| `UD` | modified by us, deleted by them | same |
| `R ` | a rename git handled by itself | nothing |

`git diff --name-only --diff-filter=U` lists what's left to do.

## 2. Renames are followed

Git detects that `utils.py` became `helpers.py` (same content, new
name), and applies the other side's changes to `utils.py` onto
`helpers.py`. You see the result as `R  app/utils.py -> app/helpers.py`,
already staged. That works as long as the renamed file stayed similar
(over 50 % by default); a rename plus a full rewrite in one commit can't
be followed. Rename in its own commit when you can.

## 3. Resolve by requirement, not by side

For each conflict ask: what must the result do? Often the answer is
"both": the release's new values **and** main's new setting; the
release's new module **and** main's removal of the legacy import.
`git checkout --ours/--theirs` (e09) only helps when one side is simply
right.

With `merge.conflictStyle zdiff3` (e09) you also see the base, which
makes "who changed what" obvious.

## 4. Test before you commit

The merge commit is code too. Run the tests (or at least import the
module) before `git commit`. If it gets messy: `git merge --abort` and
start again, or keep the state and fix up with a follow-up commit
before pushing.

## 5. Make the next one smaller

- Merge `main` into long-running release branches regularly (or the
  release back into main), so conflicts come in small portions.
- `git config --global rerere.enabled true` records your resolutions and
  replays them if the same conflict appears again (e09).
