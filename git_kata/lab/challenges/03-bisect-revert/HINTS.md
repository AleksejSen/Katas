# Hints: the commit that broke pricing

- A test script: exit 0 when the rules hold, 1 when they don't, and
  **125** when `price.py` can't be imported (bisect then skips that
  commit). For example, in `~/practice/03/test_price.sh`:
  ```sh
  #!/bin/sh
  python3 -B -c 'import price' 2>/dev/null || exit 125
  python3 -B -c 'from price import final_price; assert final_price(100, "SUMMER") == 80'
  ```
- `git bisect start main v3.0`, then `git bisect run sh ../test_price.sh`.
- `git rev-parse refs/bisect/bad` is the culprit; save it, then
  `git bisect reset`.
- `main` is shared, so don't reset: `git revert --no-edit HASH`, then
  `git push`.
