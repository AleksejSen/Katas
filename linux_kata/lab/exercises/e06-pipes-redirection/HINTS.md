# Hints: pipes and redirection

1. `>` redirects FD 1.
2. `2>`
3. `> file 2>&1` (in this order!) or `&>`.
4. `>>` and `2>/dev/null`, run it twice.
5. `./noisy.sh 2>&1 >/dev/null | wc -l`. Read "Order matters" in LEARN.
6. `./report.sh | tee ~/answers/e06/q6 | tee -a all-reports.log`, or
   `tee -a all-reports.log ~/answers/e06/q6`? Careful: `-a` applies to every file.
7. `echo enabled=yes | sudo tee -a /etc/kata-e06.conf`
8. `xargs rm < cleanup.list` breaks names at spaces. Try `xargs -d '\n'`,
   or `tr '\n' '\0' | xargs -0`. Run `xargs -t` to see what it does.
9. `cat > banner.txt << 'EOF'`. The quotes around EOF matter.
10. `diff <(ls dirA) <(ls dirB) > ~/answers/e06/q10`
11. `echo $?` right after the pipeline. Then `set -o pipefail` and run it
    again.
12. `bc <<< '2^20'`
13. `seq FIRST STEP LAST` with a negative step, and `-s,` for the separator.
14. `mkdir -p gen` and `touch gen/server{01..12}.log` (or
    `seq -f 'gen/server%02g.log' 1 12 | xargs touch`). Sum: `seq -s+ 1 250 | bc`
    or `seq 250 | awk '{s += $1} END {print s}'`.
15. `comm` needs sorted input: `comm -12 <(sort staff-hr.txt) <(sort staff-it.txt)`.
    `-12` hides the "only in 1" and "only in 2" columns.
16. `xargs -I{} cp {} saved/ < backup.list`. `-I{}` runs one command per
    line and puts the line where `{}` is.
