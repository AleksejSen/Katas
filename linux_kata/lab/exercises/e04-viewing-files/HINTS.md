# Hints: viewing files

1. `head -n`
2. `tail -n`
3. `sed -n '100,110p'`, or `head -n 110 | tail -n 11`.
4. `tail -n +N` starts **at** line N.
5. `wc -l < app.log` prints only the number. `wc -l app.log` adds the name.
6. `wc -c`
7. `less -N app.log`, type `/checksum mismatch` and press Enter. The line
   number is on the left. (Checking yourself: `grep -n`.)
8. `head -n 3 app.log | tac`
9. `cat -A config.ini` shows a TAB as `^I`. Then `cat -n`, or
   `cat -A config.ini | grep -n '\^I'`.
10. `strings firmware.bin | grep FWVER`
11. `wc -l logs/*.log`: look at the last line. `cat logs/*.log | wc -l`
    gives just the number.
12. `tail -f live.log`, or `tail -f live.log | grep ALERT`.
13. `diff -u OLD NEW`. The order decides what is `-` and what is `+`.
14. `cd downloads && sha256sum -c SHA256SUMS`. Add `--quiet` to see only
    failures.
15. `cmp a.bin b.bin`
16. `comm -23 FILE1 FILE2`: `-2` hides the lines only in file 2, `-3`
    hides the lines in both.
17. `diff -r` compares directories recursively, `-q` only says *that*
    files differ.
