# Solution: setting up git

```bash
# 1. identity
git config --global user.name "Kata Student"
git config --global user.email "student@example.com"

# 2. editor
git config --global core.editor nano

# 3-5. aliases
git config --global alias.st status
git config --global alias.lg 'log --oneline --graph --all'
git config --global alias.last 'log -1 HEAD'

# 6. the top folder of the repository
git config --global alias.root 'rev-parse --show-toplevel'
#    or a shell alias, which runs from the top folder:
#    git config --global alias.root '!pwd'

# 7. a setting for this repository only (no --global)
cd ~/practice/e00/work
git config user.email work@example.com

# 8. where does the value come from?
git config --show-origin user.email > ~/answers/e00/q8

# 9. the system-wide value
git config --system kata.secret > ~/answers/e00/q9

# 10. remove a setting
git config --global --unset kata.remove-me

# 11. system (/etc/gitconfig) < global (~/.gitconfig) < local (.git/config)
printf 'system\nglobal\nlocal\n' > ~/answers/e00/q11
```

Check what you have with `git config --list --show-origin`. In `work/`,
`user.email` appears twice: the global one and the local one. Git uses the
last one it reads, the local one.
