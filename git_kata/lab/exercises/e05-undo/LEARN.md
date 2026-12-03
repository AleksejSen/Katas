# Learn: undoing things

Git has several "undo" commands, and they do very different things. The
question to ask first is: **has this already been shared (pushed)?**

- Not shared yet: you may rewrite history. Move the branch back with
  `git reset`.
- Shared: never rewrite. Add a new commit that undoes the old one with
  `git revert`.

For files (not commits), `git restore` brings back a version from the
index or from any commit.

---

## 1. What a branch is, and what `reset` moves

A branch is just a pointer to a commit. `HEAD` points to the branch you
are on. A commit points to its parent:

```
A ← B ← C ← D        main → D,   HEAD → main
```

`git reset X` moves **the branch** (and with it HEAD) to commit X:

```
$ git reset --soft HEAD~2

A ← B ← C ← D        main → B
                      C and D are no longer on any branch
```

C and D are not deleted right away. They are simply no longer reachable
from a branch; `git reflog` still knows them for weeks (exercise e16).

`HEAD~2` means "two commits before HEAD". Any commit name works:
`git reset a3d8842`, `git reset main~1`.

## 2. The three modes

The mode says how much **besides the branch** is reset:

| Mode | Branch | Index (staged) | Working directory |
|------|--------|----------------|-------------------|
| `--soft` | moved | kept | kept |
| `--mixed` (default) | moved | reset to the commit | kept |
| `--hard` | moved | reset to the commit | **reset to the commit** |

So after `git reset MODE HEAD~1`, the changes of the undone commit are:

- `--soft`: still **staged**, ready to commit again
- `--mixed`: in your files, **unstaged**
- `--hard`: **gone**, together with any uncommitted changes

### `--soft`: squash the last commits

```
$ git log --oneline
a3d8842 wip 3
6afca4c wip 2
c597aac wip
cf6cb89 Initial commit
$ git reset --soft HEAD~3
$ git status
On branch main
Changes to be committed:
  (use "git restore --staged <file>..." to unstage)
	new file:   search.py
$ git commit -m "Add search feature"
```

The three commits become one, with exactly the content of `wip 3`.

### `--mixed`: undo a commit and redo it differently

```
$ git reset HEAD~1
$ git status --short
?? config.ini
?? secrets.txt
$ git add config.ini
$ git commit -m "Add config"
```

The commit is undone, the files are untouched, and you stage again
what really belongs in the commit.

### `--hard`: throw everything away

```
$ git reset --hard HEAD~2
HEAD is now at aaee1f5 Add lives
```

`--hard` overwrites your files. **Uncommitted** changes are lost for
good: git never stored them. Committed work can still be found in the
reflog. Before a `--hard`, run `git status` and `git stash` (e13) or
commit anything you might want.

Two everyday uses:

```bash
git reset --hard                # throw away all uncommitted changes (to HEAD)
git reset --hard origin/main    # make my branch exactly like the server's (e15)
```

## 3. Undo a reset

Git remembers the previous position in `ORIG_HEAD` (and in the reflog):

```bash
git reset --hard HEAD~2         # oops
git reset --hard ORIG_HEAD      # back to where you were
```

`ORIG_HEAD` is also set by merge and rebase, so use it right away.

## 4. `git revert`: undo with a new commit

`revert` does not change history. It creates a **new** commit that does
the opposite of an old one:

```
A ← B ← C ← D ← E ← C'        C' undoes what C did
```

```
$ git revert --no-edit 673dc28
[main f347778] Revert "Change rounding"
 1 file changed, 1 insertion(+), 1 deletion(-)
$ git log -1
commit f347778fd56b190ad7709b507fbb2da314932028
Author: Kata Student <student@git-lab>

    Revert "Change rounding"

    This reverts commit 673dc288a5a6125a9372ce928dfb3b9fad01789f.
```

- Without `--no-edit`, git opens the editor with that message. Add
  **why** you reverted.
- Any commit can be reverted, not just the last one. If later commits
  changed the same lines, you get a conflict to resolve (exercise e09),
  then `git revert --continue` (or `--abort`).
- `git revert -n HASH` (no commit) applies the opposite changes to the
  index and lets you commit them yourself, e.g. several reverts in one
  commit.
- Reverting a merge commit needs `-m 1` to say which side to keep
  (challenge 04).

**Everybody who already has C** gets C' with their next pull, and
nothing breaks. That is why revert is the way to undo shared commits.

## 5. Bring back one file: `restore --source`

```bash
git restore --source=HASH prices.csv        # the file as it was in HASH
git restore --source=HEAD~3 -- src/         # a whole folder
git restore --source=main --staged --worktree file   # index and disk
git show HASH:prices.csv > /tmp/old.csv     # just look at it, change nothing
```

`restore --source` changes only the file on disk (add `--staged` for the
index too). The branch does not move, so nothing is rewritten; commit
the old version as a new change.

The older spelling `git checkout HASH -- prices.csv` does the same but
also stages the file.

## 6. Which tool when?

| Situation | Command |
|-----------|---------|
| unstage a file | `git restore --staged FILE` |
| throw away changes in a file | `git restore FILE` |
| throw away all uncommitted changes | `git reset --hard` (+ `git clean -fd` for new files) |
| fix the last commit (message, forgotten file) | `git commit --amend` (e06) |
| combine the last N commits | `git reset --soft HEAD~N` + commit |
| undo the last commit, keep the work | `git reset HEAD~1` |
| delete the last commits completely | `git reset --hard HEAD~N` |
| undo a commit that is **pushed** | `git revert HASH` |
| an old version of one file | `git restore --source=HASH FILE` |
| undo the reset you just did | `git reset --hard ORIG_HEAD` |

---

## Cheat sheet

| Command | Effect |
|---------|--------|
| `git reset --soft X` | branch → X, changes staged |
| `git reset X` | branch → X, changes unstaged in your files |
| `git reset --hard X` | branch → X, changes deleted |
| `git reset --hard` | discard all uncommitted changes |
| `git reset --hard ORIG_HEAD` | undo the last reset/merge/rebase |
| `git revert X` | new commit that undoes X |
| `git revert --no-edit X` | ... with the default message |
| `git revert -n X Y` | apply both reverts, commit yourself |
| `git restore --source=X FILE` | FILE as in commit X |
| `git show X:FILE` | print FILE as in commit X |
