# File I/O: redirection, here-docs, file descriptors, process substitution

**Scenario:** a script talks to files all the time: it reads input,
writes reports, logs errors separately, and generates config files. Each
task is a script `qN.sh` in `~/practice/e07/` (already there, empty); the
checker runs it and looks at what it prints **and** at the files it writes.

Practice files: `~/practice/e07/`

`servers.txt` lists servers, `old.txt` and `new.txt` are two versions of a
package list.

---

## Tasks

1. `q1.sh` writes `Hello, File!` to `out/q1.txt` (**overwrite**), then
   **appends** `This is appended.`, then prints the file. Running it twice
   must give the same file (2 lines), not 3 or 4 lines.
2. `q2.sh` prints each line of `servers.txt` with a line number:
   `1: web-01`. Read the file with `while read`, keep your own counter.
3. `q3.sh` runs `ls servers.txt /nonexistent`. **Stdout** goes to
   `out/q3.out`, **stderr** to `out/q3.err`. Then it prints
   `out: N lines, err: M lines` (counts of the two files).
4. `q4.sh` writes `out/app.conf` with a **here-document** in which
   `$USER` and `$(hostname)` **are expanded**, but the line
   `path=$HOME/app` keeps a literal `$HOME`. The file must be exactly:
   ```
   # generated for student on bash-lab
   user=student
   path=$HOME/app
   ```
   (The script prints nothing.)
5. `q5.sh` counts the **words** in its first argument with `wc -w` and a
   **here-string**, and prints the number.
6. `q6.sh` opens `servers.txt` on **file descriptor 3** with `exec`, reads
   the **first two lines** from FD 3 with `read -u 3` (or `<&3`), prints
   them, and closes FD 3.
7. `q7.sh` prints the lines that are in `new.txt` but **not** in
   `old.txt` (both unsorted), using `comm` and **process substitution**
   (no temporary files). One per line, sorted.
8. `q8.sh` defines `log() { ... }` that appends `[LEVEL] message` to
   `out/q8.log`, and `err` messages also to **stderr**. Then it runs
   `log INFO starting`, `log ERROR disk full`, `log INFO done`.
   After a run, `out/q8.log` holds the three lines; the script's
   **stderr** shows only `[ERROR] disk full`; stdout is empty.
9. `q9.sh` sends **all** output of the script from that point on into
   `out/q9.log` with a single `exec` line, then runs `echo one`,
   `echo two >&2`, `echo three`. Nothing appears on the terminal;
   `out/q9.log` has `one`, `two`, `three`.
10. `q10.sh` reads **stdin** if no argument is given, else the file named
    in `$1`, and prints the lines in **upper case**.
    `echo hi | bash q10.sh` and `bash q10.sh servers.txt` both work.

`out/` exists already. When you are done: `kata check e7`.
