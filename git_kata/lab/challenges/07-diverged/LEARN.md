# Learn: when your push is rejected

```
 ! [rejected]        main -> main (fetch first)
error: failed to push some refs to '...'
hint: Updates were rejected because the remote contains work that you do not
hint: have locally.
```

The server only accepts a push that **adds** to its branch
(fast-forward). Someone pushed first, so your branch and the server's
have diverged. Never "solve" this with `--force` on a shared branch:
that deletes your teammates' commits from the server.

## Integrate, then push

```bash
git fetch
git log --oneline --graph --all          # see both sides
git log --oneline main..origin/main      # what they pushed
git log --oneline origin/main..main      # what you have
```

Two ways to integrate (e15):

| | `git pull --rebase` | `git pull --no-rebase` |
|--|---------------------|------------------------|
| result | your commits replayed on top of theirs | a merge commit joining both |
| history | one straight line | a fork and a join |
| conflicts | resolved per replayed commit | resolved once, in the merge |

Your commits are not pushed yet, so rebasing them is safe.

## Resolving during the rebase

```bash
git pull --rebase                 # stops at the conflicting commit
git status                        # which file, which commit
# edit: combine both sides
git add FILE
git rebase --continue             # or --abort to go back to before the pull
```

Remember that in a rebase `HEAD` / "ours" is the **upstream** (the
team's code) and "theirs" is **your** commit being replayed (e10).

Combine, don't choose: the team's refactoring and your feature both have
to survive. Run the code or tests before you push.

## Avoiding it

- `git pull --rebase` before you start and before you push.
- Push small pieces often; long offline sessions mean big conflicts.
- `git config --global pull.rebase true` makes plain `git pull` rebase.
