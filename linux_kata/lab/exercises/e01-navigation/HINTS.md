# Hints: navigation

1. `cd ~/practice/e01/srv`, `ls`, `cd <Tab>`... Some directories have many
   subdirectories, and only one path leads to the treasure. `ls -R | less`
   and `tree` are allowed if you get lost. Once you are in the right
   directory: `pwd > ~/answers/e01/q1`.
2. `ls -a` also shows `.` and `..`. There is a capital-letter variant that
   doesn't.
3. `ls -t` sorts by time, newest first. `head -n1` keeps the first line.
4. `ls -S` sorts by size.
5. `ls -l /etc` and count lines starting with `d` (`grep -c '^d'`), or
   `find /etc -maxdepth 1 -mindepth 1 -type d | wc -l`.
6. Count how many levels you have to climb (`..`) before you can go down.
7. `ls -i`. Keep only the number: `ls -i big.dat | cut -d' ' -f1` or
   `stat -c %i big.dat`.
8. `readlink current` prints exactly what is stored in the link.
9. `tree -a` prints a summary line at the end. Or `find ... -type f | wc -l`.
10. `mkdir` has a flag that creates parents. `touch` creates empty files.
11. `pushd DIR` changes directory and remembers where you were. `dirs -v`
    numbers the stack, 0 is where you are now.
12. `realpath` (or `readlink -f`) follows every symlink.
