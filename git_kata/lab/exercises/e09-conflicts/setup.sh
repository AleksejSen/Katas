#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
ensure_identity

# simple/: both sides changed the same line
new_repo "$P/simple"
put greeting.txt "Hello world" "" "This file greets visitors."
save "Add greeting" greeting.txt
git switch -q -c feature/welcome
put greeting.txt "Hello world and welcome" "" "This file greets visitors."
save "Welcome visitors" greeting.txt
git switch -q main
put greeting.txt "Hello, world!" "" "This file greets visitors."
save "Punctuate the greeting" greeting.txt
git rev-parse main > "$STATE/simple_main"; git rev-parse feature/welcome > "$STATE/simple_feat"

# lockfile/: two files, one side wins in each
new_repo "$P/lockfile"
put deps.lock "requests==2.0" "flask==1.0"
put settings.ini "[app]" "debug = false"
save "Initial commit" deps.lock settings.ini
git switch -q -c feature/deps
put deps.lock "requests==2.31" "flask==3.0" "click==8.1"
put settings.ini "[app]" "debug = true"
save "Upgrade dependencies" deps.lock settings.ini
git switch -q main
put deps.lock "requests==2.1" "flask==1.1"
put settings.ini "[app]" "debug = false" "workers = 4"
save "Tune settings" deps.lock settings.ini
git rev-parse main > "$STATE/lock_main"; git rev-parse feature/deps > "$STATE/lock_feat"

# code/: a real conflict in code: both sides changed merge sort
new_repo "$P/code"
cat > mergesort.py <<'PY'
def merge(left, right):
    result = []
    i = j = 0
    while i < len(left) and j < len(right):
        if left[i] <= right[j]:
            result.append(left[i])
            i += 1
        else:
            result.append(right[j])
            j += 1
    result.extend(left[i:])
    result.extend(right[j:])
    return result


def merge_sort(items):
    if len(items) <= 1:
        return list(items)
    middle = len(items) // 2
    left = merge_sort(items[:middle])
    right = merge_sort(items[middle:])
    return merge(left, right)
PY
put test_sort.py "from mergesort import merge_sort" "" "assert merge_sort([3, 1, 2]) == [1, 2, 3]" "assert merge_sort([]) == []" 'print("basic tests ok")'
save "Add merge sort" mergesort.py test_sort.py
git switch -q -c feature/reverse
sed -i 's/^def merge(left, right):$/def merge(left, right, reverse):/;
        s/^        if left\[i\] <= right\[j\]:$/        if (left[i] >= right[j]) if reverse else (left[i] <= right[j]):/;
        s/^def merge_sort(items):$/def merge_sort(items, reverse=False):/;
        s/^    left = merge_sort(items\[:middle\])$/    left = merge_sort(items[:middle], reverse)/;
        s/^    right = merge_sort(items\[middle:\])$/    right = merge_sort(items[middle:], reverse)/;
        s/^    return merge(left, right)$/    return merge(left, right, reverse)/' mergesort.py
save "Add reverse sorting" mergesort.py
git switch -q main
sed -i 's/^def merge(left, right):$/def merge(left, right, key):/;
        s/^        if left\[i\] <= right\[j\]:$/        if key(left[i]) <= key(right[j]):/;
        s/^def merge_sort(items):$/def merge_sort(items, key=lambda x: x):/;
        s/^    left = merge_sort(items\[:middle\])$/    left = merge_sort(items[:middle], key)/;
        s/^    right = merge_sort(items\[middle:\])$/    right = merge_sort(items[middle:], key)/;
        s/^    return merge(left, right)$/    return merge(left, right, key)/' mergesort.py
save "Sort by a key function" mergesort.py
git rev-parse main > "$STATE/code_main"; git rev-parse feature/reverse > "$STATE/code_feat"

# delete/: one side deleted a file the other side changed
new_repo "$P/delete"
put old_api.py "def fetch(): return 'v1'"
put api.py "def fetch(): return 'v2'"
save "Initial commit" old_api.py api.py
git switch -q -c feature/fix
put old_api.py "def fetch(): return 'v1, fixed'"
put api.py "def fetch(): return 'v2, fixed'"
save "Fix both APIs" old_api.py api.py
git switch -q main
git rm -q old_api.py
commit "Remove the old API"
git rev-parse main > "$STATE/del_main"; git rev-parse feature/fix > "$STATE/del_feat"

give_to_student
