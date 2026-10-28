#! /usr/bin/env sh

cd exercise || exit

problems=0
fail() {
  echo "  - $1"
  problems=$((problems + 1))
}

echo "Checking Part 2 (merge into master)..."
if [ -f .git/MERGE_HEAD ]; then
  fail "A merge is still in progress. Finish it with 'git commit' (or start over with 'git merge --abort')."
fi
if ! git merge-base --is-ancestor feature-chocolate master 2>/dev/null; then
  fail "feature-chocolate has not been merged into master yet."
fi
if [ -n "$(git rev-parse --verify -q master^2)" ]; then
  if git grep -q -E '^(<<<<<<<|=======|>>>>>>>)' master -- '*.txt'; then
    fail "master still contains conflict markers (<<<<<<<, =======, >>>>>>>)."
  fi
  if ! git show master:dessert.txt | grep -q '^Portion: Large$'; then
    fail "dessert.txt lost 'Portion: Large' - a non-conflicting change from feature-strawberry was thrown away."
  fi
  if ! git show master:dessert.txt | grep -q '^Price: 4 EUR$'; then
    fail "dessert.txt lost 'Price: 4 EUR' - a non-conflicting change from feature-chocolate was thrown away."
  fi
  if ! git show master:dessert.txt | grep -q '^Sauce: Fudge$'; then
    fail "dessert.txt has no 'Sauce: Fudge'. Look at BASE: only feature-chocolate changed the sauce."
  fi
  for item in Strawberries Cream Cocoa 'Dark Chocolate'; do
    if ! git show master:ingredients.txt | grep -q "^$item\$"; then
      fail "ingredients.txt is missing '$item' - both sides only added lines, so keep both."
    fi
  done
else
  fail "master has no merge commit on top."
fi

echo "Checking Part 3 (rebase of feature-vanilla)..."
if [ -d .git/rebase-merge ] || [ -d .git/rebase-apply ]; then
  fail "A rebase is still in progress. Use 'git rebase --continue' (or '--abort')."
elif ! git merge-base --is-ancestor master feature-vanilla 2>/dev/null; then
  fail "feature-vanilla is not rebased on top of master yet."
else
  if [ -n "$(git rev-list --merges master..feature-vanilla)" ]; then
    fail "feature-vanilla contains merge commits - it should be rebased, not merged."
  fi
  if git grep -q -E '^(<<<<<<<|=======|>>>>>>>)' feature-vanilla -- '*.txt'; then
    fail "feature-vanilla still contains conflict markers."
  fi
fi

if [ -n "$(git ls-files --others --exclude-standard -- '*.orig')" ]; then
  fail "There are leftover *.orig backup files. Remove them (see 'mergetool.keepBackup' in the README)."
fi

if [ "$problems" -eq 0 ]; then
  echo "Well done! All conflicts are resolved and both histories look right."
else
  echo "You have $problems thing(s) left to fix."
fi
