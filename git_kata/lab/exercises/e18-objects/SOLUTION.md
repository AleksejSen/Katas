# Solution: git objects

```bash
cd ~/practice/e18/obj
a=~/answers/e18

# 1-6
git rev-parse main:README.md > $a/q1
git cat-file -p main
git cat-file -p main | head -n1 > $a/q2         # tree ...
git cat-file -p main | grep -c '^parent' > $a/q3
git ls-tree main > $a/q4
git ls-tree -r main                              # README.md and docs/copy-of-readme.md: same blob
echo docs/copy-of-readme.md > $a/q5
git rev-parse main:src > $a/q6

# 7. a blob
blob=$(echo 'hello kata' | git hash-object -w --stdin)
echo "$blob" > $a/q7
git cat-file -t "$blob"                          # blob

# 8. tree -> commit -> branch, with a temporary index
export GIT_INDEX_FILE=$(mktemp -u)
git read-tree main
git update-index --add --cacheinfo "100644,$blob,hello.txt"
tree=$(git write-tree)
commit=$(git commit-tree "$tree" -p main -m "Made by hand")
git update-ref refs/heads/handmade "$commit"
rm -f "$GIT_INDEX_FILE"; unset GIT_INDEX_FILE
git log --oneline -2 handmade
git status                                       # still on main, clean

# 9-11
cat .git/HEAD > $a/q9
git gc
ls .git/objects/pack
echo snapshot > $a/q11
```
