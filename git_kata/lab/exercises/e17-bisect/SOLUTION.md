# Solution: bisect

By hand, each step looks like this:

```text
$ git bisect start main v1.0
Bisecting: 14 revisions left to test after this (roughly 4 steps)
[83adbb7fb15948093fb18181c4c936968485be97] Write backup docs
$ grep color logo.txt
color: blue
$ git bisect good
Bisecting: 7 revisions left to test after this (roughly 3 steps)
[4a258eafee915f4b6e6fa83f6a94af7fef5319e9] Write import docs
...
... is the first bad commit
```

The same, scripted (the test: is the logo still blue?):

```bash
a=~/answers/e17

# 1-3
cd ~/practice/e17/manual
git bisect start main v1.0
git bisect run sh -c 'grep -q "color: blue" logo.txt'
bad=$(git rev-parse refs/bisect/bad)
echo "$bad" > $a/q1
git log -1 --format=%s "$bad" > $a/q2
git bisect reset

# 4-6
cd ~/practice/e17/auto
git bisect start main v2.0
git bisect run sh test.sh
bad=$(git rev-parse refs/bisect/bad)
echo "$bad" > $a/q4
git bisect log | grep '^# skip' | sed 's/^# skip: \[[0-9a-f]*\] //' > $a/q5
git bisect reset
git revert --no-edit "$bad"
sh test.sh && echo "tests pass"

# 7
echo 125 > $a/q7
```
