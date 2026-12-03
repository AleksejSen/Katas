# Learn: merging

`git merge OTHER` brings the work of another branch into the branch you
are on. Depending on how the two branches relate, git either just moves
your branch forward (fast-forward) or creates a **merge commit** with
two parents. This guide shows both, how to choose, and how to get out of
a merge.

---

## 1. Fast-forward

If your branch has not moved since the other branch started, there is
nothing to combine. Git just moves your branch forward:

```
before:  A ← B              main
               ↖
                C ← D       feature/a

after:   A ← B ← C ← D      main, feature/a
```

```
$ git switch main
$ git merge feature/a
Updating 3957de0..4ad5f00
Fast-forward
 a.txt | 2 ++
 1 file changed, 2 insertions(+)
 create mode 100644 a.txt
```

No new commit is made. The history stays a straight line, and nobody
can tell later that there was a branch.

## 2. Three-way merge and merge commits

If both branches have new commits, git creates a **merge commit** that
has both tips as parents:

```
before:  A ← B ← E          main
               ↖
                C ← D       feature/b

after:   A ← B ← E ← M      main       M has two parents: E and D
               ↖     ↙
                C ← D       feature/b
```

```
$ git merge feature/b
Merge made by the 'ort' strategy.
 b.txt | 2 ++
 1 file changed, 2 insertions(+)
 create mode 100644 b.txt
$ git log --oneline --graph
*   cec47ad Merge branch 'feature/b'
|\
| * d188ef0 feature/b: step 2
| * 25e254d feature/b: step 1
* | 6f6cf16 Update app
|/
* 494f000 Add app
* 1df9b22 Initial commit
```

"Three-way" because git compares three snapshots: the two tips and their
**merge base** (B, where they split). A change made on only one side
since B is taken; a change made on both sides to the same lines is a
**conflict** (e09). `git merge-base main feature/b` prints B.

Without `--no-edit`, git opens the editor with the message
`Merge branch 'feature/b'`. Save and quit to accept it.

A merge commit is an ordinary commit with two `parent` lines:

```
$ git cat-file -p HEAD
tree b05eefc42dcda8f87b4e4ba17fcda5d8529d17d4
parent 6f6cf1620e48db43d026d1421f766737bf6a737f
parent d188ef08ad4b26cbd5bddb6aa176e09e928f9ed3
author Kata Student <student@git-lab> 1796290961 +0000
committer Kata Student <student@git-lab> 1796290961 +0000

Merge branch 'feature/b'
```

The **first parent** is the branch you were on (main), the second the
branch you merged. So `HEAD~1` (= `HEAD^1`) walks main's own history and
`HEAD^2` is the merged branch's tip.

```bash
git log --first-parent --oneline   # main's own history: merges, no feature commits
git log --merges                   # only merge commits
git log --no-merges                # everything except merge commits
```

## 3. Choosing the kind of merge

```bash
git merge feature             # fast-forward if possible, else a merge commit
git merge --no-ff feature     # always a merge commit
git merge --ff-only feature   # only fast-forward; refuse otherwise
git merge --squash feature    # stage all of feature's changes, don't commit
```

| Option | Result | Use when |
|--------|--------|----------|
| (none) | ff or merge commit | the default |
| `--no-ff` | always a merge commit | you want the history to show "this was feature X" |
| `--ff-only` | straight line or error | you never want accidental merge commits (e.g. updating main from the server) |
| `--squash` | one normal commit, made by you | the branch's commits are messy; only the result matters |

```
$ git merge --ff-only feature/d
fatal: Not possible to fast-forward, aborting.
```

**Squash** puts all changes in the index, then you commit:

```
$ git merge --squash feature/e
Squash commit -- not updating HEAD
$ git commit -m "Add feature e"
```

The new commit has **one** parent. git does not record that feature/e
was merged, so `git branch -d feature/e` refuses (use `-D`), and merging
feature/e again later would try to apply the same changes twice.
Hosting sites call this "Squash and merge".

Set a default with `git config --global merge.ff only` (or `false`).

## 4. When a merge stops

If both sides changed the same lines, git stops in the middle:

```
$ git merge feature/x
Auto-merging app.py
CONFLICT (content): Merge conflict in app.py
Automatic merge failed; fix conflicts and then commit the result.
$ git status
On branch main
You have unmerged paths.
  (fix conflicts and run "git commit")
  (use "git merge --abort" to abort the merge)
```

You can resolve the conflict (e09) or back out:

```bash
git merge --abort          # back to exactly the state before the merge
```

Merge needs a clean start: with uncommitted changes in files the merge
would touch, git refuses to begin. Commit or stash first.

## 5. Undoing a merge

Not pushed yet: move the branch back to the first parent.

```bash
git reset --hard HEAD~1        # HEAD~1 = the first parent = main before the merge
git reset --hard ORIG_HEAD     # merge saves the old position here
```

After a fast-forward, `HEAD~1` is **not** where you were (no merge
commit was made); use `ORIG_HEAD` or the reflog.

Already pushed: `git revert -m 1 MERGE` creates a commit that undoes
the merge's changes. `-m 1` means "keep parent 1 (main), drop what the
other side brought". Bringing that branch back later has a trap;
challenge 04 is about it.

## 6. After the merge

A merged branch is no longer needed; its commits are part of main:

```bash
git branch --merged            # branches you can safely delete
git branch -d feature/b
```

---

## Cheat sheet

| Task | Command |
|------|---------|
| merge into current branch | `git merge BRANCH` |
| accept the default message | `git merge --no-edit BRANCH` |
| always a merge commit | `git merge --no-ff BRANCH` |
| only fast-forward | `git merge --ff-only BRANCH` |
| one commit with all changes | `git merge --squash BRANCH` + `git commit` |
| cancel a stopped merge | `git merge --abort` |
| undo an unpushed merge | `git reset --hard HEAD~1` (or `ORIG_HEAD`) |
| undo a pushed merge | `git revert -m 1 MERGE` |
| where did they split? | `git merge-base A B` |
| main's own history | `git log --first-parent` |
| parents of a commit | `git log -1 --format=%P`, `git cat-file -p HASH` |
