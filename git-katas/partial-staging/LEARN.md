# Learn: Partial staging with `-p`

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Hunk**: one block of changes plus a few unchanged lines around it.
  Changes close to each other end up in the same hunk, and `s` splits
  them.
- **The staging area is a draft of the next commit.** `-p` lets you write
  that draft line by line instead of file by file.
- **Small, focused commits** are easier to review, to `git revert` and to
  search with `git bisect`. A bug fix should not depend on a half-finished
  feature in the same commit.
- **A file can be partly staged.** `git status` then lists it under both
  "Changes to be committed" and "Changes not staged for commit", and
  `git status -s` shows `MM`. That is exactly what you want here.
- **Always check before committing**: `git diff --staged` shows what will
  be committed, and `git diff` what will not.

## Commands

`git add -p` / `git stage -p` go through the differences between the
**working directory** and the **staging area** and copy the hunks you
accept into the staging area. Without a file name they go through every
changed file. They never touch new, untracked files: use
`git add -N <file>` first ("intent to add") to make those show up.

```bash
git add -p                 # all tracked files
git add -p calc.py         # one file
git stage -p src/          # one folder
```

`git restore --staged -p` goes through the differences between the
**staging area** and **HEAD** and puts back the HEAD version of each hunk
you accept. Your working directory is not touched, so the edit stays,
just unstaged. It is the reverse of `git add -p`. The older spelling is
`git reset -p`.

`git restore -p` goes through the differences between the **working
directory** and the **staging area** and throws away each hunk you
accept. Like plain `git restore`, it destroys edits that were never
committed. The older spelling is `git checkout -p`.

The same `-p` flag also works for `git stash -p` (stash only some hunks)
and `git commit -p` (pick hunks and commit them in one step).

**When `s` is not offered**: Git can only split a hunk where an
unchanged line separates two changes. For changes on neighbouring lines,
use `e`. Your editor opens with the hunk. To leave out an added line
(`+`), delete it. To keep a removed line (`-`), change its `-` to a
space. Save and close, and Git stages what is left.

## Real-world use

- Before every commit, `git add -p` instead of `git add .` doubles as a
  review of your own change. You catch debug output, commented-out code
  and secrets before they reach the history.
- Split a long day of mixed work into commits that each do one thing.
- `git restore --staged -p` after an accidental `git add .` or `git add -A`.
- `git stash -p` to put away one experiment while keeping the rest.
- Make it the default: `git config --global alias.ap 'add -p'`, then `git ap`.
