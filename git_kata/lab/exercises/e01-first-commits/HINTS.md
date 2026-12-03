# Hints: first commits

1. `cd ~/practice/e01/notes && git init`
2. Look for the heading `Untracked files:`.
3. `git add README.md`, check with `git status`, then `git commit -m "..."`.
4. `git add` takes several files at once.
5. `git commit -a` stages every change to files git already tracks, then
   commits. Add the line with `echo "buy milk" >> todo.txt` (two `>`!).
6. In the editor: line 1 is the subject, line 2 empty, then the body.
   Lines starting with `#` are ignored. Save and quit to commit. On the
   command line, two `-m` options make a subject and a body.
7. `git log --oneline`: the first commit is at the **bottom**.
8. Count the lines of `git log --oneline`, or `git rev-list --count HEAD`.
9. `mkdir drafts && touch drafts/.gitkeep`, then add and commit.
   The name `.gitkeep` is only a convention; git has no special rule for it.
10. `git rm FILE` deletes the file and stages the deletion. `git mv OLD
    NEW` renames and stages. Then one `git commit`.
11. `git log --format=%s` (`%s` is the subject).
