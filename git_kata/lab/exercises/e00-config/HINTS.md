# Hints: setting up git

1. `git config --global user.name "Your Name"`, the same for `user.email`.
2. `git config --global core.editor nano`
3. `git config --global alias.st status`. After that `git st` works.
4. Quote the value because it has spaces: `alias.lg 'log --oneline ...'`.
5. `git config --global alias.last 'log -1 HEAD'`
6. Git can print the top folder for you: `git rev-parse --show-toplevel`.
   An alias may hold any git command with its options. (An alias that
   starts with `!` runs a shell command instead, from the top folder:
   `'!pwd'` works too.)
7. Without `--global`, `git config` writes to `.git/config` of the
   repository you are in. `cd` there first, or use `git -C <dir> config`.
8. `git config --show-origin user.email`, run inside `work/`.
9. `git config --system --list` shows the system file, or just
   `git config kata.secret`.
10. `git config --global --unset <key>`
11. The global file is `~/.gitconfig`, the local one `.git/config`. Which
    one should win when both set `user.email`?
