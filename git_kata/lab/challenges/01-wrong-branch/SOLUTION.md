# Solution: committed on the wrong branch

```bash
cd ~/practice/01/shop
git log --oneline --graph --all

# 1. park the unfinished work
git stash

# 2. give the commits a name, then move main back
git branch feature/cart
git reset --hard origin/main

# 3. feature/cart: keep only what comes after the search commit
search=$(git log feature/cart --format=%h --grep='^Search: add index$')
git rebase --onto main "$search" feature/cart

# 4. the search commit goes to its own branch
git switch feature/search
git cherry-pick "$search"
git push

# 5. back to the cart, with the unfinished work
git switch feature/cart
git stash pop
git log --oneline --graph --all
git status --short
```

Another way: create `feature/cart` from `main` (origin/main) and
cherry-pick the three cart commits onto it; the result is the same.
