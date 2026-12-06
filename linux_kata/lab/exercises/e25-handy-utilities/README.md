# Handy utilities: the small tools that save the day

**Scenario:** a grab bag of everyday jobs. Each one has a small, specialised
tool that does it in one line: path handling, patching files, splitting, peeking at raw bytes, encodings, templates, time limits,
duplicates and locking.

Practice files: `~/practice/e25/` · Answers: `~/answers/e25/`

---

## Paths

1. Print the file name of `/var/log/nginx/access.log.2.gz` **without**
   the directory **and without** `.gz` → `q1`.
2. Print just its **directory** → `q2`.
3. `~/practice/e25/links/current` is a symlink to a symlink. Print the
   **absolute path** it finally points to → `q3`.
4. A script needs a scratch **directory** that no other user can guess or
   hijack. Write the command that creates one and prints its name → `q4`.

## Patch

5. `fix.patch` is a unified diff for `app.conf`. **Apply** it.
6. Now compare `app.conf.orig` with the patched `app.conf` in **unified**
   format. How many lines start with `+` or `-`, not counting the two
   header lines (`---`/`+++`)? → `q6`.

## Split and raw bytes

7. Split `big.log` into pieces of **1000 lines** named `part_aa`,
   `part_ab`, ...
8. `firmware.bin` has a serial number hidden at **byte offset 512**,
   **15 bytes** long. Extract it with `dd` → `q8`.
9. Decode `secret.b64` → `q9`.
10. `mystery.bin` has no file extension. Show its first **4 bytes** in hex,
    without spaces (like `cafebabe`) → `q10`. What kind of file is it?
    (`file` knows, but the "magic bytes" are how `file` knows.)

## Text conversions

11. `sizes.txt` lists sizes in bytes. Convert them to human-readable
    **binary (IEC)** units like `1.5K` → `q11`.
12. `cities-latin1.txt` is in Latin-1 (ISO-8859-1) and looks broken in
    your terminal. Convert it to UTF-8 as `cities-utf8.txt`.
13. Render the template `nginx.conf.tpl` into `nginx.conf` with
    `APP_PORT=8080` and `APP_HOST=app01.example.com`. The nginx variable
    `$app` must **stay** as it is.

## Time limits, duplicates, locking

14. `kata-forever` never ends. Run it with a **2-second time limit** and
    save the **exit status** you get → `q14`.
15. Some files in `photos/` have identical content under different
    names. List **every** file that has at least one duplicate (names
    only, one per line) → `q15`.
16. A cron job runs `/usr/local/bin/backup.sh` every 5 minutes, but a
    backup sometimes takes longer than 5 minutes, and two must never run
    at the same time. Write the **crontab line** that skips a run while
    the previous one still holds a lock → `q16`.

## More converting

17. `limits.txt` lists sizes like `2G` and `512M` (binary units). Convert
    them to plain **bytes** → `q17`.

When you are done: `kata check e25`. Stuck? `kata hint e25`.
