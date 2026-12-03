# Hints: ignoring and cleaning

1. One pattern per line: `build/`, `node_modules/`, `*.log`, `*.tmp`,
   `.env`. A pattern without a `/` matches in every folder. Check with
   `git status`.
2. A line starting with `!` un-ignores: `!important.log`. It must come
   **after** `*.log`, because the last matching line wins.
3. `git rm --cached debug.log` removes it from the index only. The commit
   then deletes it from the repository, but not from your disk.
4. A leading `/` anchors a pattern to the folder of the `.gitignore`:
   `/TODO`.
5. `.git/info/exclude` has the same format as `.gitignore` but is never
   committed.
6. Write `*.swp` into a file such as `~/.gitignore_global`, then
   `git config --global core.excludesFile ~/.gitignore_global`.
7. `git check-ignore -v logs/error.log`
8. `git clean -n -d > ~/answers/e04/q8`. `-d` includes untracked folders.
9. `git clean -f -d`. Without `-f` git refuses to delete anything.
10. `-X` limits `git clean` to ignored files, and paths limit it further:
    `git clean -n -d -X build/ node_modules/` first, then `-f`.
11. Compare `-x` and `-X` in `git help clean`.
