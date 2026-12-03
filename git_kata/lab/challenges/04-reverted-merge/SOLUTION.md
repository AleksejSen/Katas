# Solution: the reverted merge

```bash
cd ~/practice/04/shop
export GIT_EDITOR=true
git log --oneline --graph --all

# what the naive merge does: only the fix tries to arrive, on a file the
# revert deleted -> CONFLICT (modify/delete); api.py would stay missing
git merge --no-edit feature/payments || true
git merge --abort

# 1. undo the revert
r=$(git log --format=%h --grep="^Revert \"Merge branch 'feature/payments'\"")
git revert --no-edit "$r"

# 2. now merge the fix
git merge --no-edit feature/payments
cat payments.py api.py
git push
```

The merge in step 2 conflicts if the reverted-back `payments.py` and the
fix touch the same lines. Here they don't: the revert of the revert
brings back the old version, and the merge applies the fix's change on
top.
