# Solution: submodules and subtree

```bash
export GIT_EDITOR=true
cd ~/practice/e21/app

# 1
git submodule add ~/practice/e21/lib.git vendor/lib
cat .gitmodules
git commit -m "Add lib as submodule"

# 2
git -C vendor/lib checkout -q v1.0
git status --short               #  M vendor/lib
git add vendor/lib
git commit -m "Pin lib to v1.0"

# 3
git submodule status > ~/answers/e21/q3     #  <hash> vendor/lib (v1.0)

# 4
git -C vendor/lib checkout -q v1.1
git add vendor/lib
git commit -m "Update lib to v1.1"

# 5
cd ~/practice/e21
git clone --recurse-submodules team-app.git team-app
cat team-app/vendor/lib/lib.py

# 6-7
cd ~/practice/e21/app
git subtree add --prefix=docs ~/practice/e21/docs.git main --squash
git subtree pull --prefix=docs ~/practice/e21/docs.git next --squash
ls docs
git log --oneline --graph | head

# 8
echo submodule > ~/answers/e21/q8
```
