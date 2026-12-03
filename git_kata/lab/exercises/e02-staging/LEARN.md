# Learn: the staging area

The staging area (the **index**) is the draft of your next commit. You
decide, file by file and even line by line, what goes in. This guide shows
how to see what is where, how to move changes between the three areas,
and how to split mixed work into clean commits.

---

## 1. The three areas, and the commands between them

```
 working directory          staging area (index)          repository (HEAD)
 the files on disk   ──add──▶   the next commit,    ──commit──▶   the last commit
                     ◀─restore─                     ◀─restore --staged─
```

| Command | From → to | Effect |
|---------|-----------|--------|
| `git add FILE` | working dir → index | stage the change |
| `git commit` | index → repository | record the staged snapshot |
| `git restore --staged FILE` | HEAD → index | unstage; the file on disk keeps the change |
| `git restore FILE` | index → working dir | **throw away** unstaged changes |

`git restore FILE` cannot be undone: the change was never saved
anywhere, so git cannot bring it back. Look at `git diff FILE` first.

Older tutorials use `git reset HEAD FILE` to unstage and
`git checkout -- FILE` to discard. They do the same as the two `restore`
commands, which are newer and clearer.

## 2. One file, three versions

A file can be different in all three areas at once. After this:

```bash
# app.py in the last commit says PRICE = 10, TAX = 0.2
sed -i 's/PRICE = 10/PRICE = 12/' app.py
git add app.py                         # staged: PRICE = 12
sed -i 's/TAX = 0.2/TAX = 0.25/' app.py  # on disk: also TAX = 0.25
```

`git status` lists `app.py` twice:

```
On branch main
Changes to be committed:
  (use "git restore --staged <file>..." to unstage)
	modified:   app.py
	modified:   config.ini

Changes not staged for commit:
  (use "git add <file>..." to update what will be committed)
  (use "git restore <file>..." to discard changes in working directory)
	modified:   README.md
	modified:   app.py
	modified:   calc.py

Untracked files:
  (use "git add <file>..." to include in what will be committed)
	new.txt
	notes.log
```

`git add` stages the file **as it is at that moment**. Later changes are
not staged automatically; add the file again to stage them too.

## 3. `git status -s`

The short form puts two letters in front of each file:

```
$ git status -s
 M README.md
MM app.py
 M calc.py
M  config.ini
?? new.txt
?? notes.log
```

```
XY file
│└─ right: working dir compared with the index   (not staged)
└── left:  index compared with HEAD             (staged)
```

| Code | Means |
|------|-------|
| `M ` | modified, staged |
| ` M` | modified, not staged |
| `MM` | staged, then modified again |
| `A ` | new file, staged |
| `D ` / ` D` | deleted, staged / not staged |
| `R ` | renamed, staged |
| `??` | untracked |

`git status -sb` adds a first line with the branch name.

## 4. Which `git diff` compares what

| Command | Compares | Shows |
|---------|----------|-------|
| `git diff` | index ↔ working dir | what you could still `add` |
| `git diff --staged` | HEAD ↔ index | what `commit` would record (`--cached` is the same) |
| `git diff HEAD` | HEAD ↔ working dir | everything since the last commit |

For the `app.py` above:

```
$ git diff --staged app.py
@@ -1,6 +1,6 @@
 from calc import add
 
-PRICE = 10
+PRICE = 12
 TAX = 0.2
```

```
$ git diff app.py
@@ -1,7 +1,7 @@
 from calc import add
 
 PRICE = 12
-TAX = 0.2
+TAX = 0.25
```

```
$ git diff HEAD app.py
@@ -1,7 +1,7 @@
 from calc import add
 
-PRICE = 10
-TAX = 0.2
+PRICE = 12
+TAX = 0.25
```

Lines with `-` are removed, `+` added, a space means unchanged context.
`@@ -1,7 +1,7 @@` says where the hunk is. Exercise e03 explains every
part of a diff.

Useful options:

```bash
git diff --name-only            # just the file names
git diff --staged --name-only   # names of the staged files
git diff --stat                 # names + how many lines changed
```

**Always run `git diff --staged` before `git commit`.** It is exactly what
you are about to record.

## 5. Ways to stage

```bash
git add file.txt          # one file
git add src/              # everything under a folder
git add .                 # everything under the current folder, new files too
git add -u                # changes to tracked files only, no new files
git add -A                # everything in the whole repository
git add '*.py'            # a pattern (quoted, so git expands it, not the shell)
git commit -a             # stage tracked files and commit (like add -u + commit)
```

`git add .` and `git commit -a` are fast but blind: they take everything,
including debug prints and private notes. Check `git status` first, or
stage on purpose.

To see what git tracks: `git ls-files`. To list untracked files:
`git ls-files --others --exclude-standard`.

## 6. Staging part of a file: `git add -p`

When one file holds several unrelated changes, stage them hunk by hunk:

```
$ git add -p calc.py
diff --git a/calc.py b/calc.py
--- a/calc.py
+++ b/calc.py
@@ -10,6 +10,8 @@ def subtract(a, b):
 
 
 def divide(a, b):
+    if b == 0:
+        raise ZeroDivisionError("b must not be 0")
     return a / b
 
 
(1/3) Stage this hunk [y,n,q,a,d,j,J,g,/,e,?]?
```

| Key | Does |
|-----|------|
| `y` / `n` | stage / skip this hunk |
| `s` | split it into smaller hunks (only shown when possible) |
| `e` | edit the hunk by hand in your editor |
| `a` / `d` | stage / skip this and all later hunks in the file |
| `q` | quit; what you staged so far stays staged |
| `?` | help |

Two changes become separate hunks when there are enough unchanged lines
between them (more than 6, because each hunk shows 3 lines of context).
If they are close together, use `s` to split, or `e` to edit.

The `-p` (patch) mode works for other commands too:

```bash
git restore --staged -p FILE   # unstage hunk by hunk
git restore -p FILE            # discard hunk by hunk
git diff --staged              # always check the result
```

A typical way to split mixed work:

```bash
git add -p calc.py          # y for the fix, n for the rest
git diff --staged           # only the fix?
git commit -m "Fix division by zero"
git add -p calc.py          # y for the feature
git commit -m "Add power function"
git restore calc.py         # drop what is left (the debug print)
```

## 7. Undo an accidental `git add .`

```bash
git add .                         # oops: notes.log is staged too
git restore --staged notes.log    # take one file back out
git restore --staged .            # or unstage everything
```

Unstaging never touches the file on disk. To keep a file out of
`git add .` for good, list it in `.gitignore` (exercise e04).

In a repository with no commits yet there is no HEAD to restore from;
use `git rm --cached FILE` to unstage there.

---

## Cheat sheet

| Task | Command |
|------|---------|
| what is where? | `git status`, `git status -s` |
| unstaged changes | `git diff` |
| staged changes | `git diff --staged` |
| all changes since last commit | `git diff HEAD` |
| names only | `git diff --name-only` (add `--staged`) |
| stage a file / part of it | `git add FILE` / `git add -p FILE` |
| unstage, keep change | `git restore --staged FILE` |
| discard unstaged change | `git restore FILE` (gone for good) |
| discard part of it | `git restore -p FILE` |
| stage tracked only | `git add -u` |
| list tracked / untracked | `git ls-files` / `git ls-files --others --exclude-standard` |
