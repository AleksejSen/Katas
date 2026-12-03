# Solution: the staging area

```bash
cd ~/practice/e02/shop
git status
git status -s
```

```text
 M README.md
MM app.py
 M calc.py
M  config.ini
?? new.txt
?? notes.log
```

Left column: staged. Right column: not staged. `app.py` has both.

```bash
# 1-4
echo app.py > ~/answers/e02/q1
git ls-files --others --exclude-standard > ~/answers/e02/q2   # or copy from git status
git diff --staged --name-only > ~/answers/e02/q3
echo MM > ~/answers/e02/q4

# 5. unstage, keep the change in the file
git restore --staged config.ini

# 6
git add README.md

# 7. commit only what is staged (no -a!)
git diff --staged             # README.md and PRICE = 12
git commit -m "Update README and app"

# 8. throw away the unstaged change
git restore app.py
```

For tasks 9 and 10, `git add -p` asks about each hunk. Interactively:

```text
$ git add -p calc.py
@@ -10,6 +10,8 @@ def subtract(a, b):
 def divide(a, b):
+    if b == 0:
+        raise ZeroDivisionError("b must not be 0")
     return a / b
(1/3) Stage this hunk [y,n,q,a,d,j,J,g,/,e,?]? y
@@ -18,6 +20,7 @@ def average(values):
 def multiply(a, b):
+    print("DEBUG multiply", a, b)
     return a * b
(2/3) Stage this hunk [y,n,q,a,d,K,j,J,g,/,e,?]? n
@@ -27,3 +30,7 @@ def clamp(x, low, high):
+def power(base, exp):
+    return base ** exp
(3/3) Stage this hunk [y,n,q,a,d,K,g,/,e,?]? n
```

(Shortened: git also shows the unchanged lines around each change.)

The same answers, piped in:

```bash
# 9. only the divide fix
printf 'y\nn\nn\n' | git add -p calc.py
git diff --staged             # check: only the ZeroDivisionError lines
git commit -m "Fix division by zero"

# 10. now two hunks are left: the debug print and power
printf 'n\ny\n' | git add -p calc.py
git commit -m "Add power function"
git restore calc.py           # drop the debug print

# 11. stage everything, then take one file back out
git add .
git restore --staged notes.log
git commit -m "Add new.txt and config"
git status -s                 # ?? notes.log
```

A file like `notes.log` should really go into `.gitignore` (exercise
e04), so `git add .` never picks it up.
