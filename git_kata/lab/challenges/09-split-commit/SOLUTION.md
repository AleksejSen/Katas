# Solution: split the big commit

```bash
cd ~/practice/09/tool
big=$(git rev-parse HEAD)
git reset HEAD~1
git status --short                    #  M README.md  M cli.py  M parser.py

# 1. only the fix hunk of parser.py (the first hunk: y, the second: n)
printf 'y\nn\n' | git add -p parser.py
git diff --staged                     # just "if not text"
git commit -m "Fix parser crash on empty input"

# 2. the rest of parser.py and cli.py
git add parser.py cli.py
git commit -m "Add --verbose flag"

# 3.
git add README.md
git commit -m "Reformat README"

git log --oneline
git diff "$big" HEAD && echo "same files as Big update"
```
