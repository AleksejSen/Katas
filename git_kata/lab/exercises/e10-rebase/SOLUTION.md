# Solution: rebase

```bash
a=~/answers/e10
export GIT_EDITOR=true     # accept the commit messages without an editor

# 1-3
cd ~/practice/e10/basic
git rev-parse feature/a > $a/q1
git switch feature/a
git rebase main
git switch main
git merge --ff-only feature/a
git branch -d feature/a
git log --oneline --graph      # one straight line

# 4-5
cd ~/practice/e10/conflict
git switch feature/c
git rebase main || true
cat config.yml
```

```text
name: app
<<<<<<< HEAD
timeout: 30
=======
timeout: 20
retries: 3
>>>>>>> 2387100 (Add retries)
log: info
```

```bash
grep '^>>>>>>>' config.yml > $a/q4
printf 'name: app\ntimeout: 30\nretries: 3\nlog: info\n' > config.yml
git add config.yml
git rebase --continue          # "Add docs" applies cleanly
git switch main

# 6. replay feature/a..feature/b onto main
cd ~/practice/e10/onto
git rebase --onto main feature/a feature/b
git log --oneline --graph --all
git switch main

# 7
echo no > $a/q7
```
