# Solution: cherry-pick

```bash
export GIT_EDITOR=true
find_commit() { git log --all --format=%h --grep="^$1\$" | head -n1; }

# 1-3
cd ~/practice/e12/pick
git cherry-pick -x "$(find_commit 'Fix crash in parser')"
git cherry-pick -x "$(find_commit 'Fix typo in docs')"
git log -1                     # ... (cherry picked from commit ...)
git cherry -v release-1.x develop
git cherry -v release-1.x develop | grep '^+' > ~/answers/e12/q3

# 4. a range: after the parent of Step 1, up to Step 3
cd ~/practice/e12/range
git cherry-pick "$(find_commit 'Step 1')~1..$(find_commit 'Step 3')"

# 5
cd ~/practice/e12/conflict
git cherry-pick "$(find_commit 'Raise timeout to 30')" || true
cat app.cfg
printf 'timeout = 30\nretries = 5\n' > app.cfg
git add app.cfg
git cherry-pick --continue

# 6. apply both, commit once
cd ~/practice/e12/nocommit
git cherry-pick -n "$(find_commit 'Fix A')" "$(find_commit 'Fix B')"
git status                     # a.py and b.py staged
git commit -m "Backport fixes"
```

The conflict in task 5 (with `merge.conflictStyle zdiff3` from e09):

```text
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
