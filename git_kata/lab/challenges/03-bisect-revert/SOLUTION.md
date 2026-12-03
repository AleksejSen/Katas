# Solution: the commit that broke pricing

```bash
cd ~/practice/03/pricing

cat > ../test_price.sh <<'SH'
#!/bin/sh
# 0 = good, 1 = bad, 125 = cannot test (price.py does not import)
python3 -B -c 'import price' 2>/dev/null || exit 125
python3 -B -c '
from price import final_price
assert final_price(100, "SUMMER") == 80
assert final_price(100, "WINTER") == 90
assert final_price(100) == 100'
SH

git bisect start main v3.0
git bisect run sh ../test_price.sh
git bisect log | grep '^#'            # one "skip" for the broken commit
git rev-parse refs/bisect/bad > ~/answers/03/q1
bad=$(cat ~/answers/03/q1)
git bisect reset

git show --stat "$bad"                # "Tidy discount code": 0.80 -> 0.98
git revert --no-edit "$bad"
sh ../test_price.sh && echo "rules hold again"
git push
```
