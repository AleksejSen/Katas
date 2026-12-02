# grep: search text with patterns

**Scenario:** the application on this server crashed overnight. You have its
log, a web access log, a config file and the source tree. Find what
matters, fast.

Practice files: `~/practice/e07/` · Answers: `~/answers/e07/`

Run all commands **from `~/practice/e07/`** so file names in the output
look like `src/app/db.py`.

---

## Tasks

`server.log`:

1. Save all lines containing `ERROR` to `q1`.
2. How many lines mention `timeout` in **any letter case**? Save the
   number to `q2`.
3. Save every line that contains **neither** `INFO` **nor** `DEBUG` to `q3`.
4. Save the lines containing `panic` **with their line numbers** to `q4`.
5. Save the lines with the **whole word** `fail`. Lines with only `failed`
   or `failure` don't count. Save them to `q5`.
6. Save every **IPv4 address** that appears in the log, sorted, each one
   once, to `q6`. Only the addresses, not the lines.
7. Save every `Traceback` line **plus the 3 lines after it** to `q7`.
8. Some lines contain the literal text `[cache.*]`. Save exactly those
   lines to `q8`. (Try it without `-F` first and see what happens.)

Other files:

9. Save `nginx.conf` **without comment lines and without empty lines** to
   `q9`. Comment lines can be indented.
10. Save every **e-mail address** in `contacts.txt`, sorted and unique, to `q10`.
11. Save the **names of the files** under `src/` that contain `TODO`, sorted,
    to `q11`.
12. Search only the **`.py`** files under `src/` for `password` in any case.
    Save the matches **with file name and line number** to `q12`.
13. In `access.log`, how many requests got a **5xx** status code (500-599)?
    Save the number to `q13`.
14. Which files in **`/etc`** contain the text `cloud-vm-01`? Save the
    paths, sorted, to `q14`. Hide the permission errors.

More options:

15. `blocklist.txt` lists IP addresses, one per line. Save every line of
    `server.log` that contains **any** of them to `q15`. Read the patterns
    from the file, don't type them.
16. Save the names of the files under `src/` that do **not** contain
    `TODO`, sorted, to `q16`.
17. Save every line of `server.log` with `panic` **plus one line before
    and one line after** it to `q17`.
18. Save only the **first 2** `WARN` lines of `server.log` to `q18`. grep
    must stop by itself, no `head`.

When you are done: `kata check e7`. Stuck? `kata hint e7`.
