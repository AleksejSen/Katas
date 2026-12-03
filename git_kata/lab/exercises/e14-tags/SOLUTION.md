# Solution: tags

```bash
cd ~/practice/e14/proj
a=~/answers/e14
at() { git log --format=%h --grep="^$1\$" main; }

git tag > $a/q1
git tag -a v1.0 -m "Version 1.0" "$(at 'Release prep 1.0')"
git tag latest
git tag -a v1.1 -m "Version 1.1" "$(at 'Release prep 1.1')"
git tag -d v1.0-rc1
git describe main > $a/q6                  # v1.1-1-g...
git log --format=%s v1.0..v1.1 > $a/q7
git cat-file -t v1.0 > $a/q8               # tag (v0.9 would say: commit)
git push origin v1.0 v1.1
git ls-remote --tags origin
git tag -f v0.9 "$(at 'Add feature A')"
git tag -l 'v1.*' > $a/q11
git show v1.0 | head -n 8
```
