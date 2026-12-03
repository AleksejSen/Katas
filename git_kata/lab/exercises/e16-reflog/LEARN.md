# Learn: the reflog and recovering work

Git almost never deletes commits right away. When a reset, rebase,
amend or branch delete makes a commit unreachable, the commit stays in
the repository, and git writes down where your branches **were** in the
**reflog** (reference log). With it you can undo nearly any mistake,
as long as the work was **committed** at some point.

---

## 1. Reading the reflog

```
$ git reflog
d34e487 HEAD@{0}: reset: moving to HEAD~2
ff8c1fa HEAD@{1}: commit: Commit 4
03ec42f HEAD@{2}: commit: Commit 3
d34e487 HEAD@{3}: commit: Commit 2
e48b0ba HEAD@{4}: commit (initial): Commit 1
```

Every time HEAD moves (commit, checkout, reset, merge, rebase, amend,
pull), git adds a line: the commit HEAD pointed to **after** the move,
its name `HEAD@{N}` (N moves ago), and what happened.

To undo the reset above: HEAD was at `ff8c1fa` one move ago.

```bash
git reset --hard HEAD@{1}        # or: git reset --hard ff8c1fa
```

## 2. Each branch has its own reflog

```
$ git reflog feature
812f898 feature@{0}: rebase (finish): refs/heads/feature onto 2983dec14af7c73ff9b20d4f80641bd1e54ba5c9
4c71359 feature@{1}: commit: Feature work 2
267acd1 feature@{2}: commit: Feature work 1
2fe74b4 feature@{3}: branch: Created from HEAD
```

`feature@{1}` is where feature pointed before its last change: here,
before the rebase. Undo the rebase:

```bash
git switch feature
git reset --hard feature@{1}
```

Time-based names work too:

```bash
git show main@{yesterday}
git diff main@{1.hour.ago} main
git log -g main                  # the reflog as a full log (-g = --walk-reflogs)
```

## 3. Typical rescues

| Lost by | Find it | Bring it back |
|---------|---------|---------------|
| `reset --hard` too far | `git reflog` | `git reset --hard HEAD@{1}` |
| `branch -D` | `git reflog` (HEAD remembers commits made on it) | `git branch NAME HASH` |
| amend | `git reflog` shows `commit (amend)` and the original below it | `git restore --source=HASH FILE`, or `git reset --hard HASH` |
| rebase | `git reflog BRANCH` | `git reset --hard BRANCH@{1}` (or `ORIG_HEAD` right after) |
| commit in detached HEAD, then switched away | `git reflog` | `git branch NAME HASH` |
| dropped stash | `git fsck --unreachable \| grep commit` | `git stash apply HASH` |

```
$ git reflog
c8f292f HEAD@{0}: checkout: moving from feature to main
281ecfa HEAD@{1}: commit: Finish feature
9a92723 HEAD@{2}: commit: Start feature
c8f292f HEAD@{3}: checkout: moving from main to feature
```

When the branch was deleted, its own reflog went with it, but HEAD's
reflog still lists `281ecfa`: `git branch feature 281ecfa`.

For scripts, `%gd` (selector) and `%gs` (subject) format reflog lines:

```bash
git reflog --format='%h %gd %gs'
git reflog | grep 'commit: Finish feature'
```

## 4. What the reflog can't save

- **Uncommitted changes.** `git reset --hard`, `git restore FILE` and
  `git clean -f` destroy changes that were never committed. Git never
  had them. (Staged-only content survives as dangling blobs; see
  `git fsck --lost-found`, but don't count on it.)
- **Other people's clones.** The reflog is local, per clone. It is not
  pushed or fetched, and a fresh clone starts with an empty one.
- **Old entries.** Defaults: entries are kept 90 days
  (`gc.reflogExpire`), entries for commits no longer reachable from any
  branch 30 days (`gc.reflogExpireUnreachable`). After that,
  `git gc` may delete the commits for good.

So: commit often, even WIP. A commit can be squashed later (e11); lost
uncommitted work is just lost.

## 5. When the reflog is no help

If a commit isn't in any reflog (for example, from a deleted stash, or
in a fresh clone), git may still have the object:

```bash
git fsck --unreachable --no-reflogs | grep commit   # commits nothing points to
git show HASH                                       # look at one
git branch rescued HASH                             # keep it
```

---

## Cheat sheet

| Task | Command |
|------|---------|
| where has HEAD been? | `git reflog` |
| where has a branch been? | `git reflog BRANCH` |
| one move ago | `HEAD@{1}`, `BRANCH@{1}` |
| at a time | `main@{yesterday}`, `main@{2.hours.ago}` |
| undo the last move | `git reset --hard HEAD@{1}` |
| restore a deleted branch | `git branch NAME HASH` |
| one file from a lost commit | `git restore --source=HASH FILE` |
| reflog as a full log | `git log -g` |
| commits nothing points to | `git fsck --unreachable --no-reflogs` |
