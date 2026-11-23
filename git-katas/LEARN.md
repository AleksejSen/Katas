# Learn: Git, from the basics to everyday teamwork

This guide explains the ideas behind the katas: how Git stores your work,
how to **read** what it prints (`git status`, `git log` and especially
`git diff`), and the commands you use every day: branches, merges,
conflicts, rebase, remotes, stash, undoing mistakes, `.gitignore` and
tags. Each section links the katas that practise it.

Read sections 1 to 11 before the basic katas and the rest as you reach
the matching katas. The cheat sheet at the end is a quick reference.

All example output is real, from small test repositories.

---

## 1. The three areas

Every file you work with lives in up to three places at once:

```
 working directory          staging area (index)          repository (HEAD)
 the files on disk   ──add──▶   the next commit,    ──commit──▶   the commits
 that you edit                  being prepared                   you have made
                     ◀─restore─                     ◀─restore --staged─
```

- **Working directory**: plain files. Your editor changes these.
- **Staging area** (also called the *index* or the *cache*): a snapshot
  of what the **next** commit will contain. `git add` copies a file from
  the working directory into it.
- **Repository**: the commits. `HEAD` means "the commit you are on now",
  usually the tip of the current branch.

A file can have a different version in each of the three places. Most of
Git's commands compare two of these places or move a file from one to
the other. Kata: [basic-staging](basic-staging/README.md).

Underneath, a commit is a **snapshot** of all files (not a list of
changes), plus the author, a message and a pointer to its **parent**
commit. The commits form a chain, newest pointing to older:

```
A ◀── B ◀── C    ◀── main ◀── HEAD
```

A **branch** is a movable name that points to one commit. `HEAD` points to
the branch you are on. Committing creates a new commit and moves the
branch forward. Diffs are computed when you ask, by comparing two
snapshots.

## 2. Setting up

```bash
git config --global user.name  "Your Name"      # goes into every commit
git config --global user.email "you@example.com"
git config --global init.defaultBranch main
git config --global core.editor "nano"          # or vim, "code --wait"
git config --global pull.rebase false           # pick a pull strategy (section 16)
git config --list --show-origin                 # every setting and the file it comes from
```

`--global` writes to `~/.gitconfig` (all your repositories). Without it,
the setting goes into `.git/config` of the current repository only.

```bash
git init                      # make the current folder a repository (creates .git/)
git clone <url>               # copy an existing repository, with all its history
git clone <url> myfolder      # ... into a folder of your choice
```

Everything Git knows lives in the hidden `.git/` folder. Delete it and
the folder is an ordinary folder again. Kata: [configure-git](configure-git/README.md).

## 3. The everyday loop

```bash
git status                    # what changed, and in which area?
git diff                      # the exact changes I have not staged yet
git add foo.txt               # stage one file
git add -p                    # stage piece by piece (Git asks for each hunk)
git diff --staged             # check exactly what will be committed
git commit -m "Explain why"   # record the staged snapshot
git log --oneline             # see the result
```

Katas: [basic-commits](basic-commits/README.md), and
[partial-staging](partial-staging/README.md) for `git add -p`.

## 4. Reading `git status`

```
$ git status
On branch main
Changes to be committed:                                   ← staging area vs HEAD
  (use "git restore --staged <file>..." to unstage)
	deleted:    gone.txt
	new file:   new.txt
	modified:   run.sh

Changes not staged for commit:                             ← working directory vs staging area
  (use "git add <file>..." to update what will be committed)
  (use "git restore <file>..." to discard changes in working directory)
	modified:   bar.txt
	modified:   foo.txt
```

- **Changes to be committed** goes into the next commit (`git diff --staged`).
- **Changes not staged for commit** stays out of it (`git diff`).
- **Untracked files** (not shown here) are files Git has never seen.
  `git add` them or list them in `.gitignore`.
- A file listed in **both** sections has been staged and then edited
  again. The commit gets the staged version.

The short form shows the same thing in two columns:

```
$ git status -s
 M bar.txt          ← column 2 (working dir): modified, not staged
 M foo.txt
D  gone.txt         ← column 1 (staging area): deleted, staged
A  new.txt          ← column 1: added, staged
M  run.sh           ← column 1: modified, staged
?? notes.txt        ← untracked
MM foo.txt          ← (example) staged AND changed again after staging
```

Read it as: **left letter = staged, right letter = not staged**.

## 5. `git diff`: which two things does it compare?

`git diff` always compares two versions. The command decides which:

```bash
git diff                      # working directory  vs  staging area   (unstaged changes)
git diff --staged             # staging area       vs  HEAD           (what will be committed)
git diff --cached             # same as --staged
git diff HEAD                 # working directory  vs  HEAD           (staged + unstaged)
git diff main                 # working directory  vs  the tip of main
git diff main feature         # tip of main        vs  tip of feature
git diff main..feature        # same as above
git diff main...feature       # merge base of the two  vs  feature
                              #   = only what feature changed since it branched off
                              #   = what a pull request shows
git diff HEAD~1 HEAD          # the previous commit  vs  the current one
git diff main -- foo.txt      # anything above, limited to some paths (after --)
```

The order matters. `git diff A B` describes how to turn **A into B**:
`-` lines are in A, `+` lines are in B. Swap A and B and every `+` and
`-` swaps too.

An empty `git diff` does not mean "nothing changed". It means nothing
**unstaged** changed. Check `git diff --staged` as well, or use
`git diff HEAD`.

Katas: [basic-staging](basic-staging/README.md),
[diff-advance](diff-advance/README.md).

## 6. Reading diff output, line by line

```
$ git diff bar.txt
diff --git a/bar.txt b/bar.txt
index 5716ca5..05dc294 100644
--- a/bar.txt
+++ b/bar.txt
@@ -1 +1 @@
-bar
+FIXME: DONT COMMIT
```

Taking it apart:

```
diff --git a/bar.txt b/bar.txt
```

The header of one file's diff. `a/` is the **old** side and `b/` the
**new** side. The `a/` and `b/` prefixes are labels, not real folders.
For a plain `git diff`, old = staging area and new = working directory.

```
index 5716ca5..05dc294 100644
```

The short IDs of the old and new **blobs** (the file contents as Git
stores them), then the file mode. `100644` is a normal file, `100755` an
executable one and `120000` a symbolic link. You can print a blob with
`git cat-file -p 5716ca5`. Kata: [objects](objects/README.md).

```
--- a/bar.txt
+++ b/bar.txt
```

The legend: lines starting with `-` come from `a/bar.txt` (old), lines
starting with `+` come from `b/bar.txt` (new).

```
@@ -1 +1 @@
```

The **hunk header**. A hunk is one block of changes with its surrounding
lines. Its full form is

```
@@ -<old start>,<old count> +<new start>,<new count> @@
```

so `-1 +1` means "old file: from line 1, 1 line. New file: from line 1,
1 line". When the count is 1, Git leaves out `,1`.

```
-bar
+FIXME: DONT COMMIT
```

The change itself. Each line starts with one character:

```
-   only in the old version (removed)
+   only in the new version (added)
    (a space) in both versions: unchanged context
```

There is no "changed" marker. A changed line shows up as the old line
with `-` followed by the new line with `+`.

So this diff says: in the working directory, line 1 of `bar.txt` changed
from `bar` to `FIXME: DONT COMMIT`, and that change is not staged yet.
A good thing to notice before you commit it.

## 7. A bigger hunk: context and counts

```
$ git diff foo.txt
diff --git a/foo.txt b/foo.txt
index fa2da6e..607934b 100644
--- a/foo.txt
+++ b/foo.txt
@@ -2,9 +2,9 @@ line 1
 line 2
 line 3
 line 4
-line 5
+line five
 line 6
 line 7
-line 8
 line 9
 line 10
+line 11
```

Three changes: line 5 was changed, line 8 removed and line 11 added.

- **Context:** the lines starting with a space are unchanged. By default
  Git shows 3 lines of context around each change so you can see where it
  is. `git diff -U1` shows 1 line, `-U0` none and `-U10` ten.
- **One hunk or many:** these changes are close enough that their
  context overlaps, so Git joins them into one hunk. Changes far apart
  get separate `@@` headers.
- **Counting:** `-2,9` means the hunk covers 9 old lines starting at line
  2. Count the space and `-` lines: 9. `+2,9` covers 9 new lines starting
  at line 2. Count the space and `+` lines: 9 again (one line removed, one
  added, so the total stays the same).
- **The text after `@@`** (`line 1` here) is not part of the change. It is
  the nearest line above the hunk that looks like a heading. In code this
  is usually the function name, which tells you where you are:

  ```
  @@ -40,6 +40,7 @@ def parse_config(path):
  ```

## 8. Special cases in the header

A **new file**: the old side is `/dev/null` and its blob ID is all zeros.

```
diff --git a/new.txt b/new.txt
new file mode 100644
index 0000000..3e75765
--- /dev/null
+++ b/new.txt
@@ -0,0 +1 @@             ← old: 0 lines; new: 1 line from line 1
+new
```

A **deleted file**: the new side is `/dev/null`.

```
diff --git a/gone.txt b/gone.txt
deleted file mode 100644
index 3367afd..0000000
--- a/gone.txt
+++ /dev/null
@@ -1 +0,0 @@
-old
```

Only the **file mode** changed (`chmod +x run.sh`). There are no lines and no
hunk.

```
diff --git a/run.sh b/run.sh
old mode 100644
new mode 100755
```

A **rename** with the same content. `similarity index` shows how much of
the content is the same (100% here):

```
diff --git a/new.txt b/renamed.txt
similarity index 100%
rename from new.txt
rename to renamed.txt
```

A **binary file**. Git cannot show it line by line:

```
diff --git a/img.bin b/img.bin
new file mode 100644
index 0000000..bdc955b
Binary files /dev/null and b/img.bin differ
```

And a file without a newline at the end gets this marker, which is not
part of the file:

```
-last line
\ No newline at end of file
+last line
```

## 9. Shorter views of a diff

When the full diff is too long, start with a summary:

```
$ git diff HEAD --stat
 bar.txt  | 2 +-          ← 2 lines touched: 1 added, 1 removed
 foo.txt  | 4 ++--
 gone.txt | 1 -
 new.txt  | 1 +
 run.sh   | 0             ← mode change only
 5 files changed, 4 insertions(+), 4 deletions(-)
```

```
$ git diff HEAD --name-status
M	bar.txt                  ← M modified, A added, D deleted, R renamed
M	foo.txt
D	gone.txt
A	new.txt
M	run.sh
```

```bash
git diff --name-only main     # only file names, handy in scripts:
git diff --name-only main | xargs grep -n TODO
```

For prose or long lines, compare words instead of lines:

```
$ git diff --word-diff foo.txt
...
line 4
[-line 5-]{+line five+}       ← [-removed-]  {+added+}
line 6
```

`--word-diff=color` shows the same thing with colours only.

## 10. Reading `git log` and `git show`

```
$ git log -1
commit 5baeea2b2ecf84056b51f741c10fa5c3053ac026     ← full commit ID (SHA)
Author: Alex <a@x>
Date:   Sun Nov 22 10:59:14 2026 +0100

    Add files                                       ← the commit message
```

```
$ git log --oneline --graph
* 8352843 Rename new.txt                            ← newest first, short ID
* fce4f39 Rework foo, drop gone.txt
* 5baeea2 Add files
```

The first 7 characters of an ID are almost always enough to name a
commit. Useful variations:

```bash
git log --oneline --graph --all    # every branch, as a tree
git log -p foo.txt                 # each commit's diff for one file
git log --stat                     # each commit's file summary
git log -S "FIXME"                 # commits that added or removed this text
git log main..feature              # commits on feature that are not on main
```

`git show` prints one commit: the log entry followed by its diff
(the commit compared with its parent).

```bash
git show                  # the current commit (HEAD)
git show fce4f39          # a commit by ID
git show HEAD~1:foo.txt   # foo.txt as it was one commit back
git show --stat HEAD      # just the summary
```

Kata: [investigation](investigation/README.md).

## 11. Naming commits

Anywhere Git expects a commit you can write:

```
HEAD            the current commit
main            the tip of a branch (a branch is a pointer to a commit)
v1.0            a tag
5baeea2         a commit ID, or its first few characters
HEAD~1          the parent of HEAD    (HEAD~ is the same)
HEAD~3          three commits back, always following the first parent
HEAD^2          the second parent of a merge commit
main@{yesterday}  where main pointed yesterday (from the reflog)
```

## 12. Branches

A branch is just a name for a commit, so branches are cheap. Make one for
every feature or fix.

```bash
git branch                     # list local branches, * marks the current one
git branch -a                  # ... including remote-tracking ones (origin/...)
git branch -v                  # ... with the last commit on each
git switch feature             # go to a branch (updates your files)
git switch -c feature          # create it and go there
git switch -c fix v1.0         # create it starting from a tag or commit
git switch -                   # back to the previous branch
git branch -m old new          # rename
git branch -d feature          # delete (refuses if it is not merged)
git branch -D feature          # delete anyway
```

`git checkout` is the older command that does both switching branches
and restoring files. `git switch` and `git restore` split those two jobs.
You will still see `git checkout -b feature` (= `git switch -c feature`)
everywhere.

```
          C ◀── D        ◀── feature ◀── HEAD
         /
A ◀── B ◀── E            ◀── main
```

**Detached HEAD**: `git switch --detach <commit>` (or `git checkout
<commit>`) puts `HEAD` on a commit instead of a branch. You can look
around and even commit, but new commits belong to no branch. Before you
switch away, keep them with `git switch -c new-branch`.

Katas: [basic-branching](basic-branching/README.md),
[detached-head](detached-head/README.md).

## 13. Merging

`git merge other` brings the commits of `other` into the **current**
branch. There are two kinds of merge.

**Fast-forward**: the current branch has no commits of its own since
`other` branched off. Git just moves the pointer forward and creates no
new commit.

```
before:  A ◀── B            ◀── main
                ╲
                 C ◀── D    ◀── feature

after:   A ◀── B ◀── C ◀── D   ◀── main, feature
```

**Three-way merge**: both branches have new commits. Git compares both
tips with their **merge base** (the last shared commit) and records the
result in a new **merge commit** with two parents.

```
before:  A ◀── B ◀── E           ◀── main
                ╲
                 C ◀── D         ◀── feature

after:   A ◀── B ◀── E ◀── M     ◀── main      (M has parents E and D)
                ╲         ╱
                 C ◀── D         ◀── feature
```

```bash
git switch main
git merge feature              # fast-forward if possible, else a merge commit
git merge --no-ff feature      # always make a merge commit (keeps the branch visible)
git merge --ff-only feature    # only fast-forward, fail otherwise
git branch -d feature          # the work is in main now
```

Katas: [ff-merge](ff-merge/README.md), [3-way-merge](3-way-merge/README.md).

## 14. Merge conflicts

When both branches changed the same lines, Git cannot choose and stops:

```
$ git merge chocolate
Auto-merging menu.txt
CONFLICT (content): Merge conflict in menu.txt
Automatic merge failed; fix conflicts and then commit the result.

$ git status -s
UU menu.txt                    ← U = unmerged: both sides changed it
```

Git writes both versions into the file between **conflict markers**:

```
<<<<<<< HEAD                   ← start: your side (the branch you are on)
Sauce: Caramel
=======                        ← divider
Sauce: Fudge
>>>>>>> chocolate              ← end: their side (the branch you merge in)
```

To resolve it, edit the file into the version you want (one side, the
other, or a mix) and **delete all three marker lines**. Then:

```bash
git add menu.txt               # "this file is resolved"
git commit                     # Git suggests a merge commit message
```

Or give up and go back to where you were:

```bash
git merge --abort
```

With `git config --global merge.conflictStyle zdiff3`, a third section
`||||||| base` shows how the lines looked **before** either side changed
them, which often makes the right choice obvious. During a conflict:

```bash
git diff                       # what is still in conflict
git checkout --ours   menu.txt # take your side for the whole file
git checkout --theirs menu.txt # take their side
git mergetool                  # open a merge tool (see nvimdiff-exercise)
```

Katas: [merge-conflict](merge-conflict/README.md),
[merge-mergesort](merge-mergesort/README.md),
[nvimdiff-exercise](nvimdiff-exercise/README.md).

## 15. Rebasing

`git rebase main` takes the commits of your current branch that are not
on `main` and **replays** them, one by one, on top of the tip of `main`.

```
before:  A ◀── B ◀── E           ◀── main
                ╲
                 C ◀── D         ◀── feature ◀── HEAD

after:   A ◀── B ◀── E ◀── C' ◀── D'   ◀── feature ◀── HEAD
```

The result is a straight history with no merge commit. `C'` and `D'`
contain the same changes as `C` and `D` but are **new commits** with new
IDs, because their parent changed.

```bash
git switch feature
git rebase main                # replay feature on top of main
# on a conflict: fix the file, git add it, then
git rebase --continue          # or: git rebase --skip / git rebase --abort
```

**Interactive rebase** rewrites your own recent commits before you share
them:

```bash
git rebase -i HEAD~3           # opens an editor with the last 3 commits:

pick   a1b2c3d Add parser
squash d4e5f6a Fix typo in parser    ← melt into the commit above
reword 0718293 Add tests             ← keep, but edit the message
# also: edit (stop to change it), drop (delete), fixup (squash, drop message)
# reorder the lines to reorder the commits
```

**The golden rule:** do not rebase commits that others already have
(that you have pushed to a shared branch). Rebasing replaces them with
new commits, and everyone else's history no longer matches. Use merge, or
`git revert`, for shared history.

Katas: [rebase-branch](rebase-branch/README.md),
[squashing](squashing/README.md),
[reorder-the-history](reorder-the-history/README.md),
[advanced-rebase-interactive](advanced-rebase-interactive/README.md),
[rebase-interactive-autosquash](rebase-interactive-autosquash/README.md).

## 16. Remotes: clone, fetch, pull, push

A **remote** is another copy of the repository, usually on a server. The
one you cloned from is called `origin`.

```bash
git remote -v                  # list remotes and their URLs
git remote add origin <url>    # connect a repository you created with git init
```

Git keeps a read-only copy of each remote branch, named like
`origin/main`. These **remote-tracking branches** only change when you
talk to the server:

```bash
git fetch                      # download new commits, update origin/*; your branches stay put
git pull                       # fetch + merge origin/main into main (or rebase, see below)
git pull --rebase              # fetch + rebase your local commits on top of origin/main
git push                       # upload your commits to the branch you track
git push -u origin feature     # first push of a new branch: create it and track it
git push --force-with-lease    # overwrite the remote after a rebase, but only if nobody
                               #   pushed in the meantime (never plain --force on shared branches)
```

`git status` and `git branch -vv` compare your branch with its
remote-tracking branch, as of the **last fetch**:

```
$ git status
On branch main
Your branch and 'origin/main' have diverged,
and have 1 and 1 different commits each, respectively.
  (use "git pull" if you want to integrate the remote branch with yours)

$ git branch -vv
* main 8f369ef [origin/main: ahead 1, behind 1] local
```

- **ahead 1**: you have 1 commit the server does not have. `git push`.
- **behind 1**: the server has 1 commit you do not have. `git pull`.
- **both (diverged)**: pull first (merge or rebase), then push. A push is
  rejected until your branch contains everything on the server.

```bash
git log main..origin/main      # what pull would bring in
git log origin/main..main      # what push would send
```

Kata: [master-based-workflow](master-based-workflow/README.md).

## 17. Stashing

`git stash` puts your uncommitted changes aside and gives you a clean
working directory, for example to switch branches quickly.

```bash
git stash                      # stash staged + unstaged changes of tracked files
git stash -u                   # ... and untracked files too
git stash push -m "wip parser" # with a name
git stash list                 # stash@{0}: On main: wip parser   (0 = newest)
git stash show -p stash@{0}    # its diff
git stash pop                  # apply the newest stash and drop it
git stash apply stash@{1}      # apply one, but keep it in the list
git stash drop stash@{1}       # delete one
```

A stash pop can conflict like a merge. Then the stash is **not** dropped,
so nothing is lost. Kata: [basic-stashing](basic-stashing/README.md).

## 18. Undoing things

Pick the command by **where** the thing you want to undo is.

In the working directory or the staging area (nothing committed):

```bash
git restore foo.txt            # throw away unstaged changes (working dir ← staging area)
git restore --staged foo.txt   # unstage, keep the edit (staging area ← HEAD)
git restore --staged -p        # unstage hunk by hunk (reverse of git add -p)
git restore -p foo.txt         # discard hunk by hunk
git restore -s HEAD~2 foo.txt  # get the version from 2 commits back
git clean -n                   # list untracked files that would be deleted
git clean -fd                  # delete untracked files and folders
```

In the last commit, not pushed yet:

```bash
git commit --amend             # add the staged changes to it / fix the message
git commit --amend --no-edit   # ... and keep the message
```

Moving the branch back with **reset**. `git reset <commit>` moves the
current branch to `<commit>`. The mode says what happens to the commits
you "removed":

```bash
git reset --soft  HEAD~1   # branch moves; changes stay STAGED      (redo the commit)
git reset --mixed HEAD~1   # branch moves; changes stay, UNSTAGED   (the default)
git reset --hard  HEAD~1   # branch moves; changes are GONE from disk too
```

In a commit that is already pushed: do not rewrite it, add a new commit
that undoes it.

```bash
git revert <commit>            # new commit with the opposite diff
git revert -m 1 <merge-commit> # revert a merge (keep parent 1, the branch you merged into)
```

`git restore` on an edited file, `git reset --hard` and `git clean -f`
destroy work that was **never committed**. Git cannot bring it back.
Committed work can almost always be recovered (next section).

Katas: [restore](restore/README.md), [partial-staging](partial-staging/README.md),
[basic-cleaning](basic-cleaning/README.md),
[amend](amend/README.md), [reset](reset/README.md),
[basic-revert](basic-revert/README.md), [reverted-merge](reverted-merge/README.md).

## 19. The reflog: your safety net

Every time `HEAD` moves (commit, switch, reset, rebase, merge) Git writes
it down in the **reflog**, a local diary kept for about 90 days.

```
$ git reflog
8f369ef HEAD@{0}: commit: local
9b59d51 HEAD@{1}: clone: from /srv/repo
```

`HEAD@{1}` means "where HEAD was one move ago". To recover from a bad
reset or rebase, find the line from before the mistake and go back:

```bash
git reflog                     # find the commit, e.g. HEAD@{3}
git reset --hard HEAD@{3}      # put the branch back there
git switch -c rescue 8f369ef   # or: put a new branch on a lost commit
```

Kata: [save-my-commit](save-my-commit/README.md). Related:
[bisect](bisect/README.md) finds the commit that broke something by
binary search through the history.

## 20. Ignoring files: .gitignore

`.gitignore` lists files Git should not offer to track: build output,
logs, secrets, editor files. It is a normal file, committed with the
project.

```gitignore
# A comment must be on its own line. Text after a pattern is part of it.

# any .log file, in any folder
*.log
# the folder build, anywhere
build/
# only in the top folder
/config.local
# exception: do track this one
!keep.log
# ** matches any number of folders
**/tmp/*.txt
```

`.gitignore` only affects **untracked** files. To stop tracking a file
that is already committed, remove it from the index but keep it on disk:

```bash
git rm --cached secrets.env
echo secrets.env >> .gitignore
git commit -m "Stop tracking secrets.env"
git check-ignore -v build/app  # which rule ignores this file?
```

The file stays in the old commits. A leaked password must be changed, not
just removed. Kata: [ignore](ignore/README.md).

## 21. Tags

A tag is a fixed name for a commit, usually a release. Unlike a branch,
it never moves.

```bash
git tag                        # list tags
git tag v1.0                   # lightweight tag on HEAD (just a name)
git tag -a v1.0 -m "Release 1.0"   # annotated tag: author, date, message (use for releases)
git tag -a v0.9 5baeea2        # tag an older commit
git show v1.0
git push origin v1.0           # tags are NOT pushed by a plain git push
git push --tags                # push all of them
git tag -d v1.0                # delete locally
```

Kata: [git-tag](git-tag/README.md).

## Cheat sheet

```
model        A ◀── B ◀── C ◀── main ◀── HEAD    commits = snapshots, branch = pointer
areas        working dir --add--> staging area --commit--> HEAD

setup        git config --global user.name/user.email   git init   git clone <url>
status       git status   git status -s   (left letter = staged, right = not staged)
diff         git diff (work vs stage)   --staged (stage vs HEAD)   HEAD (work vs HEAD)
             git diff A B  (A -> B)   A...B (B since it branched)   -- path
summary      --stat   --name-status   --name-only   --word-diff   -U<n>
history      git log --oneline --graph --all   -p   --stat   -S text   A..B
one commit   git show [commit]   git show commit:path
names        HEAD  HEAD~1  HEAD~3  HEAD^2  main  v1.0  5baeea2  HEAD@{2}

branch       git branch [-a -v -d -D -m]   git switch [-c] name   git switch -
merge        git merge X   --no-ff   --ff-only   --abort
conflict     <<<<<<< ours  =======  theirs >>>>>>>   edit, git add, git commit
rebase       git rebase main   --continue/--skip/--abort   git rebase -i HEAD~N
remote       git remote -v   git fetch   git pull [--rebase]   git push [-u origin B]
             ahead = push   behind = pull   diverged = pull, then push
             git push --force-with-lease  (after rebase, never on shared branches)
stash        git stash [-u]   list   show -p   pop   apply   drop
undo         git restore f   git restore --staged f   git clean -fd
             git commit --amend   git reset --soft/--mixed/--hard X   git revert X
rescue       git reflog   git reset --hard HEAD@{N}   git switch -c rescue <id>
ignore       .gitignore   git rm --cached f   git check-ignore -v f
tags         git tag -a v1.0 -m msg   git push origin v1.0 / --tags

diff output  diff --git a/old b/new        header, a/ = old side, b/ = new side
             index 5716ca5..05dc294 100644   old..new blob IDs, file mode
             --- a/file  +++ b/file      - lines are old, + lines are new
             @@ -start,count +start,count @@ context   one hunk
             "-" removed   "+" added   " " unchanged context
             /dev/null = file did not exist   0000000 = no blob
```
