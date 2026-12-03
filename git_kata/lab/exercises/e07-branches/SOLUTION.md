# Solution: branches

```bash
cd ~/practice/e07/proj
a=~/answers/e07
git log --oneline --graph --all

# 1-3
git branch --show-current > $a/q1               # feature/login
git branch --merged main > $a/q2                # bugfix, main
git rev-list --count main..feature/login > $a/q3

# 4
git switch main
git switch -c feature/search
echo "def search(): pass" > search.py
git add search.py
git commit -m "Add search"

# 5. create without switching
h=$(git log main --format=%h --grep='^Release 1.0$')
git branch hotfix "$h"

# 6
git branch -m feature/login feature/auth

# 7
git branch -d bugfix

# 8-9
git rev-parse spike > $a/q8
git branch -d spike || true      # error: the branch 'spike' is not fully merged
git branch -D spike

# 10. detached HEAD
git switch --detach "$h"
git status | head -n1 > $a/q10   # HEAD detached at ...

# 11. commit, then give the commit a branch
echo "EXPERIMENT = True" >> app.py
git commit -am "Experiment on 1.0"
git switch -c experiment-1.0

# 12
git switch main
git branch
```

Had you switched to `main` right after the commit in task 11, git would
have warned:

```text
Warning: you are leaving 1 commit behind, not connected to
any of your branches:

  3f2a1b0 Experiment on 1.0

If you want to keep it by creating a new branch, this may be a good time
to do so with:

 git branch <new-branch-name> 3f2a1b0
```
