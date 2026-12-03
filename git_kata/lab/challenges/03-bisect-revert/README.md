# The commit that broke pricing

**Scenario:** a customer complains: the `SUMMER` code gives only 2 %
off instead of 20 %. In release `v3.0` it was right. Since then there
have been 120 commits, most with useless messages like `Update ci
(#1042)`. Find the commit that broke it and undo it. `main` is shared
with the whole team.

Repository: `~/practice/03/pricing/` (remote `origin` = `~/practice/03/server.git`)

The rules for `final_price(amount, code)` in `price.py`:

- `final_price(100, "SUMMER") == 80`
- `final_price(100, "WINTER") == 90`
- `final_price(100) == 100`

Warning: somewhere in the history there is a commit where `price.py`
does not even import (a syntax error). That commit can't be judged.

## What must be true at the end

1. The hash of the commit that broke the SUMMER discount is in
   `~/answers/03/q1`.
2. No bisect is in progress.
3. `main` keeps its whole history and gets **one** new commit that
   undoes the culprit (git's default revert message), so the three rules
   hold again.
4. The fix is pushed to `origin`.

Do it with `git bisect run` and a small test script that you write. Keep
the script **outside** the repository, so bisect doesn't change it.

Check with `kata check 3`.
