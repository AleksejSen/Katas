# Learn: splitting commits

One commit should do one thing. Then it can be reviewed, reverted,
cherry-picked and bisected on its own. When a commit does several
things, split it.

## The last commit

```bash
git reset HEAD~1          # undo the commit, keep its changes in the files (e05)
git add -p FILE           # stage hunk by hunk (e02)
git diff --staged         # check
git commit -m "..."       # first piece
...                       # repeat for the other pieces
```

## An older commit

```bash
git rebase -i COMMIT~1    # mark the commit "edit" (e11)
git reset HEAD~1          # when the rebase stops there
git add -p ... && git commit ...   # the pieces
git rebase --continue
```

## When hunks are too close

`git add -p` offers `s` to split a hunk into smaller ones, if there are
unchanged lines between the changes. If not, use `e` to edit the hunk:
delete the `+` lines you don't want to stage now (or turn `-` lines into
context by replacing the `-` with a space).

## Checking the result

The split must not change the end result:

```bash
big=$(git rev-parse HEAD)          # before you start
...
git diff "$big" HEAD               # empty: same files
```

If you forgot to save the hash, the reflog has it (e16).

## Good commits, in short

- one logical change per commit;
- the subject says what, the body says why (e01);
- every commit builds and passes tests (e11 `--exec`), so bisect
  works (e17).
