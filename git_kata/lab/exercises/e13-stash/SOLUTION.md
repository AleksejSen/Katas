# Solution: stash

```bash
a=~/answers/e13

# 1-3
cd ~/practice/e13/work
git stash push -u -m "half-done login"
git status                       # clean
git switch main
echo "LIMIT = 100" > bug.py
git commit -am "Fix urgent bug"
git switch feature/login
git stash pop --index            # restore the index too
git status --short               # M  config.ini /  M app.py / ?? notes.txt

# 4-6
cd ~/practice/e13/multi
git stash list
```

```text
stash@{0}: On main: bigger font
stash@{1}: On main: experiment colors
stash@{2}: On main: old junk
```

```bash
echo 'stash@{1}' > $a/q4
git stash apply stash@{1}
git stash drop stash@{2}         # old junk
git stash show --name-only stash@{0} > $a/q6

# 7. branch at the stash's base commit, apply, drop
cd ~/practice/e13/branch
git stash branch fix-from-stash stash@{0}

# 8
cd ~/practice/e13/partial
git stash push b.py
git status --short               #  M a.py
```
