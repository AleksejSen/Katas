# Hints: undoing things

1. `git reset --soft HEAD~3` moves `main` back three commits and leaves
   all their changes staged. Then one `git commit`.
2. `git reset HEAD~1` (mixed) moves `main` back and unstages the changes;
   the files on disk are untouched. Then add only `config.ini`.
3. `git rev-parse HEAD > ~/answers/e05/q3`
4. `git reset --hard HEAD~2`. `--hard` also resets the index and the
   working directory, so staged and unstaged changes are gone.
5. Find the commit with `git log --oneline`, then `git revert HASH`. Git
   opens the editor for the message: just save and quit (or add
   `--no-edit`).
6. `git log --oneline -- prices.csv` to find `Add kiwi`, then
   `git restore --source=HASH prices.csv` and commit. (The older way:
   `git checkout HASH -- prices.csv`.)
7. to 9. Look at the table in the guide (`kata learn e5`).
