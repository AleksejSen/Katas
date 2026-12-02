# Handy utilities: the small tools that save the day

**Scenario:** a grab bag of everyday jobs. Each one has a small, specialised
tool that does it in one line: path handling, comparing and patching
files, splitting, peeking at raw bytes, encodings, templates, time limits,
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

## Compare and patch

5. `fix.patch` is a unified diff for `app.conf`. **Apply** it.
6. Now compare `app.conf.orig` with the patched `app.conf` in **unified**
   format. How many lines start with `+` or `-`, not counting the two
   header lines (`---`/`+++`)? → `q6`.
7. `a.bin` and `b.bin` are binary files that differ somewhere. At which
   **byte** (as `cmp` counts) do they first differ? → `q7`.
8. `users-2023.txt` and `users-2024.txt` are sorted user lists. Which users
   are in 2023 but **no longer** in 2024? → `q8`.

## Split and raw bytes

9. Split `big.log` into pieces of **1000 lines** named `part_aa`,
   `part_ab`, ...
10. `firmware.bin` has a serial number hidden at **byte offset 512**,
    **15 bytes** long. Extract it with `dd` → `q10`.
11. Decode `secret.b64` → `q11`.
12. `mystery.bin` has no file extension. Show its first **4 bytes** in hex,
    without spaces (like `cafebabe`) → `q12`. What kind of file is it?
    (`file` knows, but the "magic bytes" are how `file` knows.)

## Text conversions

13. `sizes.txt` lists sizes in bytes. Convert them to human-readable
    **binary (IEC)** units like `1.5K` → `q13`.
14. `cities-latin1.txt` is in Latin-1 (ISO-8859-1) and looks broken in
    your terminal. Convert it to UTF-8 as `cities-utf8.txt`.
15. Render the template `nginx.conf.tpl` into `nginx.conf` with
    `APP_PORT=8080` and `APP_HOST=app01.example.com`. The nginx variable
    `$app` must **stay** as it is.

## Time limits, duplicates, locking

16. `kata-forever` never ends. Run it with a **2-second time limit** and
    save the **exit status** you get → `q16`.
17. Some files in `photos/` have identical content under different
    names. List **every** file that has at least one duplicate (names
    only, one per line) → `q17`.
18. A cron job runs `/usr/local/bin/backup.sh` every 5 minutes, but a
    backup sometimes takes longer than 5 minutes, and two must never run
    at the same time. Write the **crontab line** that skips a run while
    the previous one still holds a lock → `q18`.

## More comparing and converting

19. `site-old/` and `site-new/` are two versions of a website. With **one**
    command, list which files **differ** and which exist **only** in one
    of them (no content, just the summary) → `q19`.
20. `limits.txt` lists sizes like `2G` and `512M` (binary units). Convert
    them to plain **bytes** → `q20`.

When you are done: `kata check e25`. Stuck? `kata hint e25`.
