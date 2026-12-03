# Solution: fixing commits

```bash
a=~/answers/e06

# 1-3
cd ~/practice/e06/amend
git rev-parse HEAD > $a/q1
git commit --amend -m "Add search"
git add test_search.py
git commit --amend --no-edit
git log --oneline              # a different hash than q1: amend made a new commit

# 4. author = your user.name/user.email
cd ~/practice/e06/root
git commit --amend --reset-author --no-edit
git log -1 --format='%an <%ae>'

# 5. amend each of the last three commits
cd ~/practice/e06/team
git rebase HEAD~3 --exec 'git commit --amend --no-edit --author="Grace Hopper <grace@example.com>"'
git log --format='%h %an <%ae> %s'

# 6. map the old names to the proper one, without rewriting
cd ~/practice/e06/mailmap
git shortlog -sne              # Ada three times
cat > .mailmap <<'END'
Ada Lovelace <ada@example.com>
Ada Lovelace <ada@example.com> <ada@old-laptop.example>
END
git shortlog -sne              # 3 Ada Lovelace, 1 Linus Torvalds
git add .mailmap
git commit -m "Add .mailmap"

# 7
echo no > $a/q7
```

`git rebase -i HEAD~3` with the `--exec` option shows the plan in your
editor first:

```text
pick 1a2b3c4 Add a
exec git commit --amend --no-edit --author="Grace Hopper <grace@example.com>"
pick 5d6e7f8 Add b
exec git commit --amend --no-edit --author="Grace Hopper <grace@example.com>"
pick 9a8b7c6 Add c
exec git commit --amend --no-edit --author="Grace Hopper <grace@example.com>"
```

The first `.mailmap` line fixes the name `A. Lovelace` for the email
`ada@example.com`. The second maps the old email (with any name) to the
proper name and email.
