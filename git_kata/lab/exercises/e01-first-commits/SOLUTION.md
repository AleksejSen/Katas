# Solution: first commits

```bash
# 1
cd ~/practice/e01/notes
git init

# 2
git status                  # README.md ideas.txt todo.txt under "Untracked files:"
echo untracked > ~/answers/e01/q2

# 3
git add README.md
git commit -m "Add README"

# 4
git add todo.txt ideas.txt
git commit -m "Add notes"

# 5. -a stages changes to tracked files before committing
echo "buy milk" >> todo.txt
git commit -a -m "Add milk to todo"

# 6. two -m options: the first is the subject, the second the body
echo "Personal notes, kept in git." >> README.md
git commit -a -m "Describe the project" -m "So I can see how my plans change over time."
```

The normal way for task 6 is `git commit -a` without `-m`. Git opens the
editor; write this, then save and quit:

```text
Describe the project

So I can see how my plans change over time.
```

```bash
# 7. the first commit is the last line of git log --oneline
git log --oneline | tail -n1 | cut -d' ' -f1 > ~/answers/e01/q7
#    or: git rev-list --max-parents=0 HEAD

# 8
git rev-list --count HEAD > ~/answers/e01/q8      # 4

# 9
mkdir drafts
touch drafts/.gitkeep
git add drafts/.gitkeep
git commit -m "Keep drafts folder"

# 10. git rm and git mv change the files AND stage the change
git rm ideas.txt
git mv todo.txt TODO.md
git status                  # deleted: ideas.txt, renamed: todo.txt -> TODO.md
git commit -m "Tidy up"

# 11
git log --format=%s > ~/answers/e01/q11
```
