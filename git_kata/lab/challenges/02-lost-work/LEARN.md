# Learn: getting lost work back

Three kinds of "lost", three places to look:

| Lost by | Still known to | Find with |
|---------|----------------|-----------|
| `reset --hard`, rebase, amend | HEAD's and the branch's reflog | `git reflog`, `git reflog BRANCH` |
| `git branch -D` | HEAD's reflog (if you had it checked out) | `git reflog \| grep commit:` |
| `git stash drop` / `clear` | nobody: an unreachable commit | `git fsck --unreachable --no-reflogs` |

## The reflog (e16)

```bash
git reflog                          # HEAD's history, newest first
git reflog --format='%h %gd %gs'    # hash, HEAD@{N}, what happened
git reset --hard HEAD@{4}           # go back there
git branch NAME HASH                # or give a lost commit a name
```

## Unreachable commits

A dropped stash leaves its commits in the object database, with nothing
pointing to them. `git fsck` lists them:

```bash
git fsck --unreachable --no-reflogs | grep commit
git show HASH                        # what is it?
git log -1 --format='%h %s' HASH     # stash commits say "On BRANCH: message"
```

A stash commit can be used like a stash:

```bash
git stash apply HASH                 # apply it here
git stash branch NAME HASH           # new branch at its base, applied
```

`git fsck --lost-found` writes unreachable commits and blobs to
`.git/lost-found/` for browsing.

## Time limits

Unreachable objects survive until garbage collection removes them:
reflog entries expire after 30 days for unreachable commits (90 for
reachable), and `git gc` prunes loose unreachable objects older than 2
weeks. Rescue things soon, and **don't run `git gc --prune=now`** while
you're still looking.

Uncommitted changes that were never staged are not in git at all, so
no tool can bring them back. Commit (or stash) early.
