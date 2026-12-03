# Solution: merge conflicts

```bash
a=~/answers/e09
export GIT_EDITOR=true     # accept default merge messages without an editor

# 1
git config --global merge.conflictStyle zdiff3

# 2-4
cd ~/practice/e09/simple
git merge feature/welcome || true
cat greeting.txt
```

```text
<<<<<<< HEAD
Hello, world!
||||||| 0194030
Hello world
=======
Hello world and welcome
>>>>>>> feature/welcome

This file greets visitors.
```

```bash
sed -n '/^|||||||/{n;p}' greeting.txt > $a/q2      # Hello world
echo HEAD > $a/q3
printf 'Hello, world! And welcome.\n\nThis file greets visitors.\n' > greeting.txt
git add greeting.txt
git commit --no-edit

# 5. a whole side per file
cd ~/practice/e09/lockfile
git merge feature/deps || true
git checkout --theirs deps.lock
git checkout --ours settings.ini
git add deps.lock settings.ini
git commit --no-edit

# 6. combine both features by hand
cd ~/practice/e09/code
git merge feature/reverse || true
cat > mergesort.py <<'PY'
def merge(left, right, key, reverse):
    result = []
    i = j = 0
    while i < len(left) and j < len(right):
        a, b = key(left[i]), key(right[j])
        if (a >= b) if reverse else (a <= b):
            result.append(left[i])
            i += 1
        else:
            result.append(right[j])
            j += 1
    result.extend(left[i:])
    result.extend(right[j:])
    return result


def merge_sort(items, key=lambda x: x, reverse=False):
    if len(items) <= 1:
        return list(items)
    middle = len(items) // 2
    left = merge_sort(items[:middle], key, reverse)
    right = merge_sort(items[middle:], key, reverse)
    return merge(left, right, key, reverse)
PY
python3 test_sort.py
python3 -c 'from mergesort import merge_sort; print(merge_sort(["ccc","a","bb"], key=len, reverse=True))'
git add mergesort.py
git commit --no-edit

# 7-8
cd ~/practice/e09/delete
git merge feature/fix || true
git status | grep old_api > $a/q7      # deleted by us:   old_api.py
git rm old_api.py
git commit --no-edit
```
