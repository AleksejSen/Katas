# Hints: reading git

1. `git status` under `Changes to be committed:` shows `renamed: A -> B`.
2. `git diff` shows `old mode 100644` / `new mode 100755` and no lines.
3. `Binary files a/... and b/... differ`
4. `git diff -w --stat` (or `--ignore-all-space`): the file that is gone
   from the list.
5. `git diff --word-diff README.md` shows `[-old-]{+new+}`.
6. `@@ -OLD_START,COUNT +NEW_START,COUNT @@`: the number after the `+`.
7. `git shortlog -sn` counts commits per author.
8. `git log -S TIMEOUT` lists commits that changed how often the text
   occurs. The oldest one introduced it (the last in the list, or add
   `--reverse`).
9. `git log --format=%s -- config/`. The `--` separates paths from options.
10. Find the commit's hash with `git log --oneline`, then
    `git show HASH:settings.ini`.
11. `git blame server.py`, or only the matching line:
    `git blame -L '/return ""/,+1' server.py`.
12. `git log -i --grep=fix --oneline | wc -l`
13. `git diff --name-only HASH HEAD` (or `HASH..HEAD`).
14. `git log --author=Grace --oneline | wc -l`, or read `git shortlog -sn`.
