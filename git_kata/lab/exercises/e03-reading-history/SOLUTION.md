# Solution: reading git

```bash
cd ~/practice/e03/app
a=~/answers/e03

# 1. the staged rename
git status
echo "notes.md -> docs/notes.md" > $a/q1

# 2-3. git diff: "old mode / new mode" and "Binary files ... differ"
git diff deploy.sh logo.png
echo deploy.sh > $a/q2
echo logo.png  > $a/q3

# 4. compare the two lists: settings.ini disappears with -w
git diff --stat
git diff -w --stat
echo settings.ini > $a/q4

# 5
git diff --word-diff README.md      # A [-small-]{+tiny+} web app ...
echo "small tiny" > $a/q5

# 6. @@ -15,7 +15,7 @@ ...: the new side starts at line 15
git diff server.py | grep '^@@'
git diff server.py | grep -m1 '^@@' | sed -E 's/.*\+([0-9]+).*/\1/' > $a/q6

# 7
git shortlog -sn                    # 5 Ada Lovelace / 4 Grace Hopper / 2 Linus Torvalds
echo "Ada Lovelace" > $a/q7

# 8. the oldest commit that changed the number of TIMEOUTs
git log -S TIMEOUT --oneline
git log -S TIMEOUT --format=%h | tail -n1 > $a/q8

# 9
git log --format=%s -- config/ > $a/q9

# 10
h=$(git log --format=%h --grep='^Add deploy script$')
git show "$h:settings.ini" > $a/q10

# 11
git blame -L '/return ""/,+1' server.py
echo "Grace Hopper" > $a/q11

# 12
git log -i --grep=fix --oneline
git log -i --grep=fix --oneline | wc -l > $a/q12

# 13
h=$(git log --format=%h --grep='^Add logo$')
git diff --name-only "$h" HEAD > $a/q13

# 14
git log --author=Grace --oneline | wc -l > $a/q14
```

`git log --grep` and `--author` take regular expressions and search the
whole message or author. `--grep='^Add logo$'` matches a line that is
exactly `Add logo`.
