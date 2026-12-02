# Hints: basics

1. `mkdir -p project/{data,logs,scripts}`
2. `echo 'Hello, Bash!' > ...` (single quotes: `!` is special in double
   quotes in an interactive shell). Then `cp` and `mv`.
3. `chmod u+x` changes one bit; `chmod 600` sets all of them.
4. `touch log{1..5}.txt`, then `ls log[2-4].txt`.
5. `rm incoming/*.tmp incoming/~*`. Check with `ls` first, or `echo` the
   pattern: `echo incoming/*.tmp`. Does `build.tmp.keep` match `*.tmp`?
6. `&&` runs the next command only on success, `||` only on failure.
   `mkdir project/data || echo exists > ~/answers/e01/q6`: which part does
   the `>` belong to?
7. `ln -s TARGET LINKNAME`. A relative target is relative to the link's
   directory.
8. `ls -A incoming | wc -l`, inside `$(...)` or on its own line.
9. `mkdir -p "$1" 2>/dev/null && echo ok || echo failed`
10. `pwd`, `cd project/logs`, `pwd`.
