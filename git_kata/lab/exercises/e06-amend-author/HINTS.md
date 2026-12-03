# Hints: fixing commits

1. `git rev-parse HEAD > ~/answers/e06/q1`
2. `git commit --amend -m "Add search"` (or without `-m` to edit the
   message in your editor).
3. `git add test_search.py`, then `git commit --amend --no-edit`.
4. `git commit --amend --reset-author --no-edit` takes the author from
   your config.
5. Rewrite each of the three commits. Interactive rebase with an `exec`
   line after every commit does it in one go:
   `git rebase -i HEAD~3 --exec 'git commit --amend --no-edit --author="..."'`.
   Or, without an editor: `git rebase HEAD~3 --exec '...'`.
6. Each line of `.mailmap` maps what was committed to the proper name:
   `Proper Name <proper@email> Commit Name <commit@email>`. A line with
   only `Proper Name <email>` fixes the **name** for that email.
7. Compare your `q1` with the hash `git log` shows now.
