# Git Kata: Partial staging with `-p`

You fixed two bugs, wrote a new feature and sprinkled debug prints around,
all in the same file. Committing the whole file would mix everything into
one commit, debug output included. With `-p` (`--patch`) Git shows your
changes one **hunk** at a time and asks, for each one, whether to stage
it. That way one messy working directory becomes several clean commits.

The same `-p` works in the other direction: `git restore --staged -p`
unstages hunk by hunk, and `git restore -p` throws hunks away.

## Setup

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

The repository has one commit with `calc.py` and `config.ini`. Both files
have uncommitted changes:

- `calc.py`: a bug fix in `subtract` (`+` should be `-`), a bug fix in
  `divide` (`//` should be `/`), a new `power` function with a line in the
  main block that calls it, and two `print("DEBUG ...")` lines.
- `config.ini`: `timeout` raised from 5 to 30 (should be committed) and
  your local database password (must **never** be committed).

## Background: the `-p` prompt

`git stage` is another name for `git add`, so `git stage -p` and
`git add -p` are the same command. For every hunk Git prints the diff and
asks:

```
(1/3) Stage this hunk [y,n,q,a,d,j,J,g,/,s,e,p,?]?
```

The keys you need most:

```
y   yes: stage this hunk
n   no: leave it out
s   split this hunk into smaller ones (only offered when that is possible)
e   edit the hunk by hand in your editor (for changes on neighbouring lines)
q   quit; hunks you already answered stay as you answered them
a   stage this hunk and all the remaining ones in this file
d   skip this hunk and all the remaining ones in this file
?   help for all the keys
```

`(1/3)` means hunk 1 of 3. After a split the counter changes, for example
to `(1/4)`. With `restore` the question changes but the keys stay the
same:

```
git restore --staged -p   →  Unstage this hunk [y,n,...]?          y = take it OUT of the staging area
git restore -p            →  Discard this hunk from worktree [...]?  y = throw the edit AWAY
```

Read each hunk before you answer. [LEARN.md](../LEARN.md) (sections 6
and 7) explains how to read them.

## The task

### Part 1: commit only the bug fixes

1. Run `git diff` and find the five changes in `calc.py`.
2. Run `git stage -p calc.py`.
   The first hunk holds the `subtract` fix **and** the first debug print.
   Split it, then stage only the fix. Stage the `divide` fix. Leave
   everything else unstaged.
3. Before committing, check what you staged with `git diff --staged`. It
   should show exactly two changed lines. Check what you left out with
   `git diff`.
4. Commit: `git commit -m "Fix subtract and divide"`

### Part 2: commit the feature

1. Run `git add -p calc.py`.
   This time the last hunk mixes the `power` function, a debug print and
   the `print(power(2, 10))` line. Split it and stage the two `power`
   parts, but not the debug print.
2. Check with `git diff --staged`, then
   `git commit -m "Add power function"`.

### Part 3: oops, `git add .`

1. Out of habit you run `git add .`. Now both debug prints **and** your
   password are staged. Check with `git status` and `git diff --staged`.
2. Run `git restore --staged -p` and unstage the two debug prints and
   the password hunk. Keep only the `timeout` change staged.
3. `git diff --staged` should now show only `timeout = 30`. Commit it:
   `git commit -m "Raise server timeout to 30 s"`

### Part 4: clean up

1. Throw the debug prints away with `git restore -p calc.py`.
2. Keep the password: it belongs in your local copy only. `git status -s`
   should show just ` M config.ini`.

## Check your work

```bash
git log --oneline
# xxxxxxx Raise server timeout to 30 s
# xxxxxxx Add power function
# xxxxxxx Fix subtract and divide
# xxxxxxx Add calculator and config

git show HEAD~2      # only: return a - b   and   return a / b
git show HEAD~1      # only: def power ... return base ** exponent ... print(power(2, 10))
git show HEAD        # only: timeout = 30
git log -p | grep -c DEBUG     # 0: no debug print was ever committed
git log -p | grep -c hunter2   # 0: the password was never committed
git diff             # only the password change is left
```

If a commit went wrong, undo it and try again: `git reset HEAD~1` moves
the branch back one commit and puts its changes back in the working
directory. Or start over with `source setup.sh`.

## Useful commands

- `git diff` and `git diff --staged`
- `git stage -p <file>` (same as `git add -p <file>`)
- `git restore --staged -p [<file>]`
- `git restore -p [<file>]`
- `git commit -m "<message>"`

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

Start in `exercise/` after `source setup.sh`.

### Part 1

```bash
git stage -p calc.py
```

```
@@ -6,10 +6,11 @@ def add(a, b):
 def subtract(a, b):
-    return a + b
+    return a - b
 ...
 def multiply(a, b):
+    print("DEBUG multiply", a, b)
(1/3) Stage this hunk [y,n,q,a,d,j,J,g,/,s,e,p,?]? s     ← fix and debug print together: split
Split into 2 hunks.
(1/4) Stage this hunk ...? y                              ← return a - b
(2/4) Stage this hunk ...? n                              ← print("DEBUG multiply" ...)
(3/4) Stage this hunk ...? y                              ← return a / b
(4/4) Stage this hunk ...? n                              ← power + debug: not now
```

```bash
git diff --staged          # return a - b, return a / b
git status -s              # MM calc.py (partly staged), M config.ini
git commit -m "Fix subtract and divide"
```

### Part 2

```bash
git add -p calc.py
```

```
(1/2) Stage this hunk ...? n                              ← print("DEBUG multiply" ...)
(2/2) Stage this hunk ...? s                              ← power, debug, print(power): split
Split into 3 hunks.
(2/4) Stage this hunk ...? y                              ← def power(...)
(3/4) Stage this hunk ...? n                              ← print("DEBUG starting")
(4/4) Stage this hunk ...? y                              ← print(power(2, 10))
```

```bash
git diff --staged
git commit -m "Add power function"
```

### Part 3

```bash
git add .
git diff --staged          # debug prints, timeout AND password: too much
git restore --staged -p
```

```
(1/2) Unstage this hunk ...? y                            ← calc.py: DEBUG multiply
(2/2) Unstage this hunk ...? y                            ← calc.py: DEBUG starting
(1/2) Unstage this hunk ...? n                            ← config.ini: timeout = 30, keep it staged
(2/2) Unstage this hunk ...? y                            ← config.ini: password
```

```bash
git diff --staged          # only timeout = 30
git commit -m "Raise server timeout to 30 s"
```

### Part 4

```bash
git restore -p calc.py
```

```
(1/2) Discard this hunk from worktree ...? y              ← DEBUG multiply
(2/2) Discard this hunk from worktree ...? y              ← DEBUG starting
```

```bash
git status -s              #  M config.ini   (only the password is left)
git log --oneline
```

Since every hunk in `calc.py` was a debug print, `git restore calc.py`
would have done the same here. `-p` matters when the file still holds
work you want to keep.

</details>

