# Solution: merging

```bash
a=~/answers/e08

# 1-2
cd ~/practice/e08/ff
git merge feature/a              # Updating ...  Fast-forward
echo fast-forward > $a/q2

# 3-5
cd ~/practice/e08/three
git merge --no-edit feature/b    # Merge made by the 'ort' strategy.
git log --oneline --graph
git log -1 --format=%P | wc -w > $a/q4
git log --first-parent --format=%s > $a/q5

# 6
cd ~/practice/e08/noff
git merge --no-ff --no-edit feature/c

# 7
cd ~/practice/e08/diverged
git merge --ff-only feature/d 2> $a/q7 || true
cat $a/q7                        # fatal: Not possible to fast-forward, aborting.

# 8
cd ~/practice/e08/squash
git merge --squash feature/e     # Squash commit -- not updating HEAD
git commit -m "Add feature e"
git branch -D feature/e

# 9
git -C ~/practice/e08/ff    branch -d feature/a
git -C ~/practice/e08/three branch -d feature/b
git -C ~/practice/e08/noff  branch -d feature/c

# 10
cd ~/practice/e08/abort
git merge feature/x | grep CONFLICT > $a/q10 || true
git status                       # You have unmerged paths.
git merge --abort

# 11
cd ~/practice/e08/undo
git reset --hard HEAD~1          # or: git reset --hard ORIG_HEAD right after the merge
```

The graph of `three/` after the merge:

```text
*   Merge branch 'feature/b'
|\
| * feature/b: step 2
| * feature/b: step 1
* | Update app
|/
* Add app
* Initial commit
```
