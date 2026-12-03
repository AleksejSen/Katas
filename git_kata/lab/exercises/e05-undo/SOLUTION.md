# Solution: undoing things

```bash
a=~/answers/e05

# 1. squash the last three commits: move back, keep everything staged
cd ~/practice/e05/soft
git reset --soft HEAD~3
git status                     # search.py staged, as it was in "wip 3"
git commit -m "Add search feature"

# 2. undo the commit, keep the files, stage again what belongs in it
cd ~/practice/e05/mixed
git reset HEAD~1               # same as --mixed
git status                     # both files untracked again
git add config.ini
git commit -m "Add config"

# 3. remember where you are before a destructive command
cd ~/practice/e05/hard
git rev-parse HEAD > $a/q3

# 4. move back and throw away everything after that
git reset --hard HEAD~2
git log --oneline              # ... Add lives
git status                     # clean

# 5. a new commit that does the opposite of "Change rounding"
cd ~/practice/e05/revert
h=$(git log --format=%h --grep='^Change rounding$')
git revert --no-edit "$h"
git log --oneline -2           # Revert "Change rounding" / Add tests

# 6. one file from an old commit
cd ~/practice/e05/restore
git log --oneline -- prices.csv
h=$(git log --format=%h --grep='^Add kiwi$')
git restore --source="$h" prices.csv
git diff                       # prices back to the old ones
git commit -am "Restore old prices"

# 7-9
echo soft   > $a/q7
echo mixed  > $a/q8
echo revert > $a/q9
```

Without `--no-edit`, `git revert` opens the editor with the message
`Revert "Change rounding"` and a line `This reverts commit ...`. Save
and quit to accept it.
