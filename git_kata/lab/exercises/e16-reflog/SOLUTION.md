# Solution: the reflog

```bash
a=~/answers/e16

# 1-2
cd ~/practice/e16/lost
git reflog
```

```text
d34e487 HEAD@{0}: reset: moving to HEAD~2
ff8c1fa HEAD@{1}: commit: Commit 4
03ec42f HEAD@{2}: commit: Commit 3
d34e487 HEAD@{3}: commit: Commit 2
e48b0ba HEAD@{4}: commit (initial): Commit 1
```

```bash
git reflog | grep 'reset: moving to HEAD~2' > $a/q1
git reset --hard HEAD@{1}

# 3
cd ~/practice/e16/deleted
git reflog | grep 'commit: Finish feature'
git branch feature "$(git reflog --format='%h %gs' | grep 'commit: Finish feature' | head -n1 | cut -d' ' -f1)"

# 4
cd ~/practice/e16/amended
git reflog                       # commit (amend): Add config / commit: Add config
old=$(git reflog --format='%h %gs' | grep -m1 '^[0-9a-f]* commit: Add config$' | cut -d' ' -f1)
git restore --source="$old" defaults.ini
git add defaults.ini
git commit -m "Restore defaults.ini"

# 5
cd ~/practice/e16/rebased
git reflog feature               # rebase (finish) ... / commit: Feature work 2 ...
git reset --hard feature@{1}

# 6-7
echo 90 > $a/q6
echo no > $a/q7
```

`%gs` in `--format` is the reflog subject (`commit: ...`, `reset: ...`),
`%gd` the selector (`HEAD@{3}`).
