# Solution: clean up the branch

```bash
cd ~/practice/05/app
git log --oneline --graph --all
git diff main --stat                 # the total change: report.py, test_report.py

# 1. replay the branch on the newest main (drops the merge commit)
git rebase main

# 2. collapse everything into the two commits we want
git reset main                       # branch = main, all changes stay in the files
git add report.py
git commit -m "Add report generator"
git add test_report.py
git commit -m "Add report tests"

git log --oneline --graph main~1..
git diff main --stat                 # the same total change as before

# 3. the branch was pushed: overwrite it, safely
git push --force-with-lease
```
