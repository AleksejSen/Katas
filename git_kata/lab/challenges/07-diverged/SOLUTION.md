# Solution: push rejected

```bash
cd ~/practice/07/shop
export GIT_EDITOR=true
git push || true                  # ! [rejected] main -> main (fetch first)
git fetch
git log --oneline --graph --all

git pull --rebase || true         # CONFLICT in checkout.py while applying "Use discount in checkout"
cat checkout.py
cat > checkout.py <<'PY'
from discount import discount


def total(items, pct=0):
    return discount(sum(items), pct)


def count(items):
    return len(items)
PY
python3 -B -c 'from checkout import total, count; print(total([100], 10), count([1, 2]))'
git add checkout.py
git rebase --continue
git log --oneline --graph
git push
```
