# Text processing: grep, sed, awk, cut, sort, uniq, tr in scripts

**Scenario:** a script's real work is often turning one text into
another: logs into counts, CSV into reports, config files into fixed
config files. Each task is a script `qN.sh` in `~/practice/e08/` (already
there, empty) that prints its result.

Practice files: `~/practice/e08/`

- `app.log`: `2024-03-01 12:00:01 LEVEL component: message`
- `people.csv`: `name,age,city,salary` with a header line
- `access.log`: web server log, the client IP is the first field, the HTTP
  status the 9th
- `app.conf`: `key = value` lines, comments (`#`) and blank lines

---

## Tasks

1. `q1.sh` prints every `ERROR` line of `app.log` (upper case, as a whole
   word), and then a last line `total: N`.
2. `q2.sh` prints the number of lines in `app.log` that contain `warn`
   in **any case** (`WARN`, `Warning`, ...).
3. `q3.sh` prints `app.conf` with every `localhost` replaced by
   `db.internal`, **comments and blank lines removed**. Use `sed`.
   (Do not change the file.)
4. `q4.sh` prints `app.conf` without its **3rd line**, using `sed`.
5. `q5.sh` prints the **names** (first field) from `people.csv`, without
   the header, one per line.
6. `q6.sh` prints `name city` (space-separated) for everyone **older than
   30**, in file order. Use `awk`.
7. `q7.sh` prints the **sum** and then the **average** of the salary
   column of `people.csv`, two lines, the average with **2 decimals**
   (`printf "%.2f"`).
8. `q8.sh` prints each **city** with the number of people in it, as
   `city count`, sorted by **count, highest first**, then by city name.
9. `q9.sh` prints the **top 3** client IPs in `access.log` by number of
   requests, as `count ip` (count first, single space), highest first.
10. `q10.sh` takes a word list on **stdin**, and prints each distinct word
    in **lower case** with its count, as `word count`, most frequent first,
    ties sorted alphabetically. Words are separated by spaces, newlines and
    punctuation (`.,;:!?`). Use `tr`.
11. `q11.sh` prints the times (`HH:MM:SS`) of the `ERROR` lines in
    `app.log`, sorted, **unique**.
12. `q12.sh` prints, for each HTTP **status code** in `access.log`, the
    number of requests as `status: count`, sorted by status.

When you are done: `kata check e8`. Stuck? `kata hint e8`.
