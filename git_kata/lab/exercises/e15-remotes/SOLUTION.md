# Solution: remotes

```bash
a=~/answers/e15

# 1-4
cd ~/practice/e15
git clone server.git mine
cd mine
git remote -v > $a/q2
git branch -r > $a/q3            # origin/HEAD -> origin/main, origin/develop, ...
git switch develop               # branch 'develop' set up to track 'origin/develop'
git switch main

# 5
echo mine > mine.txt
git add mine.txt
git commit -m "Add my feature"
git push

# 6. Grace pushes first, so your push is rejected
../teammate.sh
echo second > second.txt
git add second.txt
git commit -m "Add second feature"
git push 2> $a/q6 || true
cat $a/q6                        # ! [rejected]  main -> main (fetch first)

# 7. replay your commit on top of hers
git pull --rebase
git push

# 8. fetch first, look, then integrate
../teammate.sh
git fetch
git log --format=%s main..origin/main > $a/q8
git merge --ff-only origin/main

# 9
git switch feature/grace
git switch main

# 10
git push origin --delete old-branch
git fetch --prune
git branch -r

# 11
git remote add upstream ~/practice/e15/upstream.git
git fetch upstream
git log --oneline -1 upstream/main

# 12-13
git switch -c feature/mine main
echo mine > feature.txt
git add feature.txt
git commit -m "Mine"
git push -u origin feature/mine
git commit --amend -m "Mine, improved"
git push --force-with-lease
```
