# Hints: file operations

1. `mkdir`, `touch`, and `log{1..5}.txt`.
2. `mkdir photos && cp inbox/*.jpg photos/`
3. `cp -r` copies, but gives the files new timestamps. Look for the
   "archive" flag. `backup/` must exist first, or name the target in full.
4. `mv` renames.
5. A glob: `inbox/report-*.txt`.
6. `rm -r`. Check what is inside with `ls -R inbox/tmp` first.
7. `rm -dangerous` fails because `rm` sees an option. Two ways out:
   `--`, or a path that starts with `./`.
8. Quotes: `mv "inbox/my file with spaces.txt" ...`, or use Tab completion.
9. `echo 'echo Hello' > script.sh`, then `chmod` with an octal number:
   owner rwx = 7, group and others nothing = 0.
10. `ln` makes hard links, `ln -s` symbolic ones. Check with `ls -li`.
11. `printf 'Hello\nWorld\n' > greeting.txt`, then `>>`.
12. `file`, or `stat -c %F`.
13. The second column of `ls -l`, or `stat -c %h`.
14. `cd batch`, then `for f in *.txt; do mv -- "$f" ...; done`.
    `${f%.txt}` is the name without `.txt` at the end.
15. The glob `*\ *` matches names with a space. `${f// /_}` replaces
    every space with `_`. Quote `"$f"`.
16. Glob `IMG_*`. `${f#IMG_}` is the name without `IMG_` at the start.
