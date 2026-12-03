# The reverted merge

**Scenario:** `feature/payments` was merged into `main` last week. In
production it charged customers 100 times too much, so someone quickly
reverted the merge on `main`. Since then the bug was fixed on
`feature/payments` (`Fix: charge the real amount`). Now payments must
come back to `main`.

The obvious `git merge feature/payments` doesn't do what you'd expect.
Try it and read what git says (then `git merge --abort`).

Repository: `~/practice/04/shop/` (remote `origin` = `~/practice/04/server.git`)

## What must be true at the end

1. `main` keeps its whole history (it's shared; nothing rewritten).
2. `main` has the **whole** payments feature: `api.py` and the fixed
   `payments.py` (as on `feature/payments`).
3. Everything else on `main` (like `Round totals`) is still there.
4. The history shows that the revert was undone (a commit
   `Reapply "..."`, which older git calls `Revert "Revert ..."`).
5. `main` is pushed.

Check with `kata check 4`.
