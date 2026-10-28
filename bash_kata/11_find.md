# Bash Kata: find

**Topics:** find tests, depth, size, time, permissions, symlinks, operators, -prune, -exec, -print0, -printf, -regex

**Reference:** [reference/10_find.md](reference/10_find.md)

---

## Setup

Run this once (and again whenever you want a clean sandbox). It builds `~/kata_lab/find/project` with files of known names, sizes, ages, permissions and symlinks, so every exercise has a definite answer.

```bash
LAB=~/kata_lab/find
rm -rf "$LAB" && mkdir -p "$LAB" && cd "$LAB" || exit 1

mkdir -p project/{src/legacy,tests,docs,build,logs/archive,empty_dir,node_modules/lodash,.git}

# Source code
printf 'def main():\n    # TODO: parse args\n    print("hi")\n' > project/src/main.py
printf 'def add(a, b):\n    return a + b\n'                    > project/src/utils.py
printf 'function help() {}\n// TODO: remove\n'               > project/src/helpers.js
printf 'export default function App() {}\n'                 > project/src/App.jsx
printf 'body { margin: 0; }\n'                               > project/src/style.css
printf 'old code\n'                                          > project/src/legacy/old_main.py.bak
printf 'old utils\n'                                         > project/src/legacy/utils.py.bak
printf 'import main\n'                                       > project/tests/test_main.py
printf 'import utils\n# FIXME flaky\n'                       > project/tests/test_utils.py

# Docs (note the mixed-case extension)
printf '# Project\n'        > project/docs/README.md
printf '# Guide\n'          > project/docs/guide.MD
printf 'some notes\n'       > project/docs/notes.txt
printf 'meeting notes\n'    > "project/docs/meeting notes 2024.txt"

# Config + hidden files
printf 'debug: true\n'      > project/config.yaml
printf 'debug: false\n'     > project/config.yml
printf 'SECRET=hunter2\n'   > project/.env
printf '[core]\n'           > project/.git/config
printf 'module.exports={}\n' > project/node_modules/lodash/index.js

# Build output with real sizes
truncate -s 2M   project/build/app.bin
truncate -s 500K project/build/output.o
truncate -s 10K  project/build/small.o

# Empty file / dir
: > project/empty.txt

# Executable script
printf '#!/bin/bash\necho run\n' > project/run.sh
chmod 755 project/run.sh
chmod 600 project/.env

# Logs with different ages
printf 'INFO start\n'   > project/logs/app.log
printf 'ERROR boom\n'   > project/logs/error.log
printf 'old\n'          > project/logs/archive/2023.log
gzip -f project/logs/archive/2023.log
touch -d '90 days ago' project/logs/archive/2023.log.gz
touch -d '40 days ago' project/logs/error.log
touch -d '2 days ago'  project/docs/notes.txt
touch -d '2024-01-15'  "project/docs/meeting notes 2024.txt"

# Symlinks (one good, one broken)
ln -s src/main.py project/link_to_main
ln -s does_not_exist project/broken_link

echo "Lab ready in $LAB"
```

Run all exercises from `~/kata_lab/find`. Write each answer as a single command unless the exercise says otherwise.

```text
project/
├── .env  .git/config  config.yaml  config.yml  empty.txt  run.sh*
├── broken_link -> does_not_exist      link_to_main -> src/main.py
├── build/       app.bin (2M)  output.o (500K)  small.o (10K)
├── docs/        README.md  guide.MD  notes.txt  "meeting notes 2024.txt"
├── empty_dir/
├── logs/        app.log  error.log (40 days old)  archive/2023.log.gz (90 days old)
├── node_modules/lodash/index.js
├── src/         main.py  utils.py  helpers.js  App.jsx  style.css
│   └── legacy/  old_main.py.bak  utils.py.bak
└── tests/       test_main.py  test_utils.py
```

---

## Part 1: Basics

### Exercise 1: Everything vs. files vs. directories

**Problem:** List
1. everything under `project`
2. only regular files
3. only directories

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 2: Count them

**Problem:** How many regular files are in `project`, hidden ones included? Answer with one number.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 3: By name

**Problem:** Find all Python files (`*.py`). Expect 4. Why don't the `.py.bak` files match?

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 4: Case-insensitive name

**Problem:** Find all Markdown files, both `README.md` and `guide.MD`.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 5: Why quote the pattern?

**Problem:** From inside `project/src`, run `find .. -name *.py` without quotes and then with quotes. Explain why the results differ. Hint: what does the shell do to `*.py` before `find` runs?

**Your solution:**

```bash
# Write your solution here
```

---

## Part 2: Depth

### Exercise 6: Top level only

**Problem:** List only the regular files directly inside `project`, without going into subdirectories.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 7: Exactly one level down

**Problem:** List regular files that are exactly one directory below `project`, such as `project/src/main.py` but not `project/run.sh` or `project/src/legacy/old_main.py.bak`.

**Your solution:**

```bash
# Write your solution here
```

---

## Part 3: Size, time, emptiness

### Exercise 8: Big files

**Problem:** Find files larger than 1 MiB, then find files larger than 100 KiB.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 9: The `-size -1M` trap

**Problem:** Run `find project -type f -size -1M`. You would expect almost every file, but you get only one. Explain why, and write a command that really means "smaller than 1 MiB".

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 10: Empty things

**Problem:** Find
1. all empty files and directories
2. only the empty directories

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 11: Old files

**Problem:** Find files modified more than 30 days ago. Expect 3.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 12: Recent files

**Problem:** Find files modified in the last 7 days, then in the last 60 minutes.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 13: Date range

**Problem:** Find files last modified during 2024 (from 2024-01-01 up to but not including 2025-01-01).

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 14: Newer than a reference file

**Problem:** Run `touch project/marker`, wait a second, then `touch project/src/utils.py`. Find files that are newer than `marker`.

**Your solution:**

```bash
# Write your solution here
```

---

## Part 4: Permissions and file types

### Exercise 15: Executables

**Problem:** Find regular files that the owner can execute.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 16: Exact permissions

**Problem:** Find files whose mode is exactly `600`. Then find files that anyone (owner, group or other) can write to.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 17: Symlinks

**Problem:** Find
1. all symlinks
2. only broken symlinks

**Your solution:**

```bash
# Write your solution here
```

---

## Part 5: Combining tests

### Exercise 18: OR

**Problem:** Find all `.py` **or** `.js` files. Expect 6, including the one inside `node_modules`.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 19: NOT

**Problem:** List files in `project/src` (recursively) that are **not** `.py` files.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 20: The precedence bug

**Problem:** This command should print `X` before every `.py` and `.js` file:

```bash
find project -name "*.py" -o -name "*.js" -exec echo X {} \;
```

It prints only the `.js` files, and the `.py` files are not printed at all. Explain why and fix it.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 21: Match on the path

**Problem:** Find all files whose path contains a `tests` directory. Then find all `.py` files that are **not** under `legacy` or `tests`.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 22: Prune heavy directories

**Problem:** Find all `.js` files while skipping `node_modules` and `.git` entirely. `find` must not descend into them; filtering the output afterwards doesn't count. Expect only `project/src/helpers.js`.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 23: Regex

**Problem:** Using `-regex`, find files named `test_<lowercase letters>.py`. Remember that `-regex` matches the **whole path**, not just the name.

**Your solution:**

```bash
# Write your solution here
```

---

## Part 6: Acting on results

### Exercise 24: Line counts

**Problem:** Show the line count of every `.py` file directly inside `project/src` using `-exec`. Then explain the difference between ending `-exec` with `\;` and with `+`.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 25: Filenames with spaces

**Problem:** `find project -name "*.txt" | xargs ls -l` fails on `meeting notes 2024.txt`. Fix it so that every `.txt` file is listed.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 26: Files containing text

**Problem:** List the `.py` and `.js` files that contain `TODO`, without searching `node_modules`.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 27: Custom output with -printf

**Problem:** Print the three largest files as `<size in bytes> <path>`, largest first.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 28: Only file names

**Problem:** Print just the base name of every `.py` file (`main.py`, not `project/src/main.py`), without using `basename`.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 29: Safe delete

**Problem:** Delete every `*.bak` file. First print what would be deleted, then delete it. Why must `-delete` come **after** the tests?

**Your solution:**

```bash
# Write your solution here
```

---

## Part 7: Challenges

### Exercise 30: Extension histogram

**Problem:** Count the files for each extension and show the top 3, most common first.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 31: Mirror only Python files

**Problem:** Copy every `.py` file into `~/kata_lab/find/backup`, keeping the directory structure (`backup/project/src/main.py`, ...).

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 32: Disk hog report

**Problem:** For each directory directly under `project`, print the total bytes of the files inside it (recursively), sorted largest first. Use `find` with `-printf` and `awk`, not `du`.

**Your solution:**

```bash
# Write your solution here
```

---

### Exercise 33: Log rotation

**Problem:** Write a command that gzips every `.log` file under `project/logs` that is older than 30 days and not already compressed. Run it with `echo` first so you can see what it would do.

**Your solution:**

```bash
# Write your solution here
```

---

<details>
<summary>Click to reveal solutions</summary>

### Solution 1
```bash
find project
find project -type f
find project -type d
```

### Solution 2
```bash
find project -type f | wc -l       # 26
# Safer with odd filenames (counts NUL separators):
find project -type f -printf '.' | wc -c
```

### Solution 3
```bash
find project -name "*.py"
# -name matches the WHOLE base name. "old_main.py.bak" ends in ".bak", so "*.py" doesn't match.
```

### Solution 4
```bash
find project -iname "*.md"
```

### Solution 5
```bash
cd project/src
find .. -name *.py      # shell expands *.py -> "main.py utils.py" BEFORE find runs
                        # => find .. -name main.py utils.py  -> error: "paths must precede expression"
find .. -name "*.py"    # find receives the literal pattern and matches it itself
cd ../..
```
If exactly one `.py` file existed in the current directory, the unquoted version would run without an error and look only for that one name, which is an even sneakier bug.

### Solution 6
```bash
find project -maxdepth 1 -type f
```

### Solution 7
```bash
find project -mindepth 2 -maxdepth 2 -type f
```

### Solution 8
```bash
find project -type f -size +1M
find project -type f -size +100k
```

### Solution 9
```bash
# -size rounds the file size UP to whole units before comparing.
# A 10K file is "1M" when counted in M units, so it is not "< 1M". Only 0-byte files are.
find project -type f -size -1024k     # rounding in KiB units: close enough
find project -type f -size -1048576c  # exact: bytes never round
```

### Solution 10
```bash
find project -empty
find project -type d -empty
```

### Solution 11
```bash
find project -type f -mtime +30
```

### Solution 12
```bash
find project -type f -mtime -7
find project -type f -mmin -60
```

### Solution 13
```bash
find project -type f -newermt 2024-01-01 ! -newermt 2025-01-01
```

### Solution 14
```bash
touch project/marker; sleep 1; touch project/src/utils.py
find project -type f -newer project/marker
```

### Solution 15
```bash
find project -type f -perm -u+x
# GNU alternative: checks whether YOU can execute it (respects ACLs, mount options)
find project -type f -executable
```

### Solution 16
```bash
find project -type f -perm 600     # exact mode
find project -type f -perm /222    # ANY of the write bits is set
```

### Solution 17
```bash
find project -type l
find project -xtype l              # GNU: a link whose target type is still "link" = broken
# Portable:
find project -type l ! -exec test -e {} \; -print
```

### Solution 18
```bash
find project -type f \( -name "*.py" -o -name "*.js" \)
```

### Solution 19
```bash
find project/src -type f ! -name "*.py"
find project/src -type f -not -name "*.py"   # same thing, GNU spelling
```

### Solution 20
```bash
# Implicit -a (AND) binds tighter than -o, so it parses as:
#   -name "*.py"  -o  ( -name "*.js" -a -exec ... )
# Also, once an action (-exec) appears, find no longer adds an automatic -print,
# so the .py branch matches but does nothing.
find project \( -name "*.py" -o -name "*.js" \) -exec echo X {} \;
```

### Solution 21
```bash
find project -path "*/tests/*" -type f
find project -name "*.py" ! -path "*/legacy/*" ! -path "*/tests/*"
```

### Solution 22
```bash
find project \( -name node_modules -o -name .git \) -prune -o -type f -name "*.js" -print
# Pattern:  <dirs to skip> -prune  -o  <what you want> -print
# The explicit -print is required, otherwise the pruned directory names are printed too.
```

### Solution 23
```bash
find project -regextype posix-extended -regex '.*/test_[a-z]+\.py'
```

### Solution 24
```bash
find project/src -maxdepth 1 -name "*.py" -exec wc -l {} +
# \;  runs the command once PER FILE:      wc -l a; wc -l b
# +   batches files into as few runs as possible: wc -l a b   (faster, shows a "total" line)
```

### Solution 25
```bash
find project -name "*.txt" -print0 | xargs -0 ls -l
# or without xargs:
find project -name "*.txt" -exec ls -l {} +
```

### Solution 26
```bash
find project -name node_modules -prune -o -type f \( -name "*.py" -o -name "*.js" \) -exec grep -l TODO {} +
```

### Solution 27
```bash
find project -type f -printf '%s %p\n' | sort -rn | head -3
```

### Solution 28
```bash
find project -name "*.py" -printf '%f\n'
```

### Solution 29
```bash
find project -name "*.bak"            # dry run
find project -name "*.bak" -delete
# Expressions run left to right. "find project -delete -name '*.bak'" deletes EVERYTHING
# first, because -delete always succeeds, and only tests the name afterwards.
```

### Solution 30
```bash
find project -type f -name "*.*" | sed 's/.*\.//' | sort | uniq -c | sort -rn | head -3
```

### Solution 31
```bash
mkdir -p backup
find project -name "*.py" -exec cp --parents {} backup/ \;
# or
find project -name "*.py" -print0 | rsync -a --from0 --files-from=- . backup/
```

### Solution 32
```bash
find project -mindepth 2 -type f -printf '%s %P\n' \
  | awk '{ split($2, p, "/"); sum[p[1]] += $1 } END { for (d in sum) print sum[d], d }' \
  | sort -rn
# %P = path relative to the starting point, so p[1] is the top-level directory name
```

### Solution 33
```bash
find project/logs -type f -name "*.log" -mtime +30 -exec echo gzip {} \;   # dry run
find project/logs -type f -name "*.log" -mtime +30 -exec gzip {} +
# "*.log" already excludes "*.log.gz", so compressed files are never touched
```

</details>
