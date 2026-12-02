# Hints: shell environment

1. `compgen -b`, then count the lines.
2. `compgen -c user`. The list can contain duplicates, so `sort -u`.
3. `type -t cd`
4. `type -P`, `command -v` or `which`.
5. `$?` holds the exit code of the **previous** command, so run `echo $?`
   right after `ls`.
6. `source ~/practice/e03/app.env` (or `. ~/practice/e03/app.env`), then
   `echo "$PORT"`. Running it with `bash app.env` does not work. Why?
7. `type ls` (or `alias ls`).
8. `alias lt='ls -ltr'` in `~/.bashrc`.
9. `export KATA_ENV=practice`
10. `export PATH="$PATH:$HOME/practice/e03/bin"`. Make sure the script is
    executable (`ls -l`), and fix it with `chmod +x` if it is not.
11. `mkcd() { mkdir -p -- "$1" && cd -- "$1"; }`
12. `type -a` shows every match, not only the first.
13. A child process only gets **exported** variables. Check with
    `declare -p COLOR SHAPE` (`-x` means exported).
14. `readonly NAME=value`. The message goes to **stderr**: `2> file`.

The checker starts a **new** interactive shell, so the settings must be in
`~/.bashrc`. Test it yourself with `bash -ic 'type lt mkcd; hello-kata'`.
