# Hints: bisect

1. `git bisect start`, `git bisect bad main`, `git bisect good v1.0`.
   Git checks out a commit in the middle. `grep color logo.txt`, then
   `git bisect good` or `git bisect bad`. Repeat until git prints
   `... is the first bad commit`. (Shortcut: `git bisect start main v1.0`.)
2. `git log -1 --format=%s HASH`, or `git bisect log` shows the subject.
3. `git bisect reset`
4. `git bisect start main v2.0`, then `git bisect run sh test.sh`. The
   output ends with the first bad commit.
5. Before you reset: `git bisect log` lists `# skip: ...`.
6. `git bisect reset`, then `git revert --no-edit HASH`, then `sh test.sh`.
7. Look at the comment at the top of `test.sh`.
