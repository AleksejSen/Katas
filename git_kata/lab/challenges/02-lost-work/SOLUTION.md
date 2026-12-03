# Solution: lost work

```bash
cd ~/practice/02/novel
git reflog
```

```text
80d253c HEAD@{0}: reset: moving to origin/main
6079e09 HEAD@{1}: reset: moving to HEAD
6079e09 HEAD@{2}: checkout: moving from alt-ending to main
b5409fb HEAD@{3}: commit: Draft an alternative ending
6079e09 HEAD@{4}: checkout: moving from main to alt-ending
6079e09 HEAD@{5}: commit: Write chapter 3
9e62beb HEAD@{6}: commit: Write chapter 2
```

`reset: moving to HEAD` is the stash: `git stash` resets your files
after saving them.

```bash
# 1. main: back to the last chapter commit, then push
ch3=$(git reflog --format='%h %gs' | grep -m1 'commit: Write chapter 3' | cut -d' ' -f1)
git reset --hard "$ch3"
git push

# 2. the deleted branch
alt=$(git reflog --format='%h %gs' | grep -m1 'commit: Draft an alternative ending' | cut -d' ' -f1)
git branch alt-ending "$alt"

# 3. the dropped stash: an unreachable commit
git fsck --unreachable --no-reflogs | grep commit
stash=$(git fsck --unreachable --no-reflogs 2>/dev/null | awk '/commit/ {print $3}' |
        while read -r c; do git log -1 --format='%H %s' "$c"; done |
        grep 'On main: character notes' | cut -d' ' -f1)
git stash branch rescued-notes "$stash"
git add notes.txt
git commit -m "Rescue character notes"
git switch main
git status
```
