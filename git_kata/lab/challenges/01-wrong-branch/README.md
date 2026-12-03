# Committed on the wrong branch

**Scenario:** a long day. You meant to work on two feature branches, but
everything went onto `main`: one commit for search, three for the
shopping cart, and you are halfway through a fourth cart change that is
not committed yet. Luckily nothing has been pushed to `main`.

Repository: `~/practice/01/shop/` (remote `origin` = `~/practice/01/server.git`)

Look first: `git log --oneline --graph --all`, `git status`.

## What must be true at the end

1. `main` is back exactly where `origin/main` is. The server's `main`
   never received any of these commits.
2. A new branch `feature/cart` starts at `main` and contains the three
   `Cart: ...` commits, in their order, and nothing else.
3. The existing branch `feature/search` gets `Search: add index` on top
   of its current commit (no cart commits), and is pushed.
4. You are on `feature/cart`, and the unfinished `total()` method is
   still in `cart.py` as an **uncommitted** change, exactly as now.

There are several good ways to do this. Don't lose the uncommitted work
on the way.

Check with `kata check 1`.
