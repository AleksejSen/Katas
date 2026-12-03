# Learn: reading status, diff and log

Most of working with git is reading what it prints. This guide takes a
diff apart line by line, covers the special cases (new, deleted, renamed,
binary, mode-only changes), and shows how to search the history: who
changed what, when, and why.

Which two things `git diff`, `git diff --staged` and `git diff HEAD`
compare is in the e02 guide. Here: how to read the result.

---

## 1. Reading diff output, line by line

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
`git cat-file -p 5716ca5` (exercise e18).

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

## 2. A bigger hunk: context and counts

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

## 3. Special cases in the header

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

## 4. Shorter views of a diff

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

## 5. Reading `git log` and `git show`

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

## 6. Naming commits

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


## 7. Searching the history

`git log` takes filters, and you can combine them:

```bash
git log --author=Grace            # author name or email matches (a regex)
git log --grep=fix -i             # message matches, -i: any case
git log --since=2024-03-01 --until="2 weeks ago"
git log -- config/                # only commits that changed config/
git log -- server.py              # ... or one file (--follow: across renames)
git log -S TIMEOUT                # added or removed the text "TIMEOUT"
git log -G 'TIMEOUT = [0-9]+'     # a changed line matches the regex
git log -3 --author=Ada -- server.py
```

The `--` separates options and revisions from **paths**. Without it,
git guesses, and complains when a name could be either.

**`-S` vs `-G`.** `-S TEXT` (the "pickaxe") finds commits where the
**number** of occurrences of TEXT changed: the commit that introduced
it, and the one that removed it. Changing `TIMEOUT = 30` to
`TIMEOUT = 60` does not count, because TIMEOUT is still there once.
`-G REGEX` finds every commit with an added or removed line that
matches, so it finds that change too.

```
$ git log -S TIMEOUT --oneline
6009384 Add timeout setting
```

Add `-p` to see the diff of each found commit, `--stat` for a summary.

## 8. Who wrote this line? `git blame`

```
$ git blame -L '/return ""/,+1' server.py
6522db50 (Grace Hopper 2024-03-01 20:00:00 +0000 10)     return ""
```

For every line: the commit that last changed it, the author, the date
and the line number. Then `git show 6522db50` tells you **why**.

```bash
git blame server.py               # the whole file
git blame -L 10,20 server.py      # lines 10 to 20
git blame -L '/def handle/,+5' server.py   # 5 lines from the first match
git blame -w server.py            # ignore whitespace-only changes
git blame HEAD~3 -- server.py     # as it was 3 commits ago
```

"Last changed" is literal: a commit that only re-indented a line takes
the blame for it. `-w` skips those, and `git log -L 10,20:server.py`
shows the full story of a range of lines.

## 9. Comparing any two commits

`git diff` takes commits, not just the three areas:

```bash
git diff A B                      # what changed from A to B
git diff A..B                     # the same
git diff HEAD~3 HEAD -- config/   # only config/
git diff --name-only A HEAD       # just the file names
git diff --stat v1.0 main         # a summary since a tag
git show A:path/to/file           # a file as it was in commit A
git show A:path/to/file > old.txt # ... saved, without touching your files
```

Whitespace options help when someone re-indented a file:

```bash
git diff -w                       # ignore all whitespace
git diff -b                       # ignore changes in the amount of whitespace
git diff --ignore-blank-lines
```

```
$ git diff --stat
 README.md    |   2 +-
 deploy.sh    |   0
 logo.png     | Bin 20 -> 20 bytes
 server.py    |   2 +-
 settings.ini |   4 ++--
$ git diff -w --stat
 README.md |   2 +-
 deploy.sh |   0
 logo.png  | Bin 20 -> 20 bytes
 server.py |   2 +-
```

`settings.ini` is gone with `-w`: its changes were only spaces.

## 10. Who did what: `git shortlog`

```
$ git shortlog -sn
     5	Ada Lovelace
     4	Grace Hopper
     2	Linus Torvalds
```

`-s` only counts, `-n` sorts by number. Without `-s` you get each
author's subjects, which is handy for release notes. Outside a pipe,
`git shortlog` reads the current branch; in a script give it a revision:
`git shortlog -sn HEAD`.

---

## Cheat sheet

| Question | Command |
|----------|---------|
| what changed, in short? | `git diff --stat`, `git diff --name-status` |
| which words changed? | `git diff --word-diff` |
| ignore whitespace | `git diff -w` |
| fewer / more context | `git diff -U0` / `-U10` |
| last N commits | `git log -N --oneline` |
| commits by someone | `git log --author=NAME` |
| commits mentioning X | `git log -i --grep=X` |
| commits touching a path | `git log -- PATH` (`--follow` for one renamed file) |
| who added / removed text | `git log -S TEXT` (or `-G REGEX`) |
| one commit | `git show HASH` (`--stat` for a summary) |
| a file in an old commit | `git show HASH:PATH` |
| who changed this line | `git blame -L START,END FILE` |
| two commits | `git diff A B` |
| commits per author | `git shortlog -sn` |
