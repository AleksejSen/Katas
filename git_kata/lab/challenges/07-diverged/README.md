# Push rejected

**Scenario:** you worked offline on the discount feature: two commits on
`main`. When you try to push, the server refuses: while you were away,
the team pushed three commits, and one of them refactored the same
function you changed.

Repository: `~/practice/07/shop/` (remote `origin` = `~/practice/07/server.git`)

Try `git push` and read the message.

## What must be true at the end

1. The server's `main` is one straight line: the team's three commits
   first, then your two (`Add discount`, `Use discount in checkout`).
   No merge commit.
2. `checkout.py` combines both sides: the team's version (`sum(...)`,
   and the new `count()` function) **and** your discount:
   `total(items, pct=0)` returns the sum minus `pct` percent, using
   `discount()`.
3. Your `main` is the same as the server's, with nothing in progress.

Check with `kata check 7`.
