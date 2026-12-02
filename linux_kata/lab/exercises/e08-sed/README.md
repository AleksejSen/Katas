# sed: edit text streams and files in place

**Scenario:** the database moved, the port changed, a script was saved on
Windows and fifty HTML pages still link over `http://`. You'll fix all of
it from the command line, without opening an editor, the way you would on
200 servers at once.

Practice files: `~/practice/e08/` · Answers: `~/answers/e08/`

Tasks marked **(print)** must **not** change the file: save sed's output to
the answer file. Tasks marked **(in place)** change the file itself.

---

## Tasks

All files are in `~/practice/e08/`.

1. **(print)** `app.conf` with **every** `localhost` replaced by
   `db.internal` → `q1`.
2. **(print)** Only **lines 5 to 10** of `lines.txt` → `q2`.
3. **(print)** `report.csv` **without its first 3 lines** → `q3`.
4. **(print)** `app.conf` **without comment lines** (`#`, possibly indented)
   and **without blank lines** → `q4`.
5. **(in place)** In `site.conf`, change `port = 8080` to `port = 9090`.
   Keep a **backup** of the original as `site.conf.bak` (sed can do this
   itself).
6. **(in place)** In `site.conf`, **comment out** the line `debug = true`
   by putting `# ` in front of it.
7. **(in place)** In `site.conf`, **insert** a new line `max_conn = 100`
   right **after** the line `[limits]`.
8. **(print)** `names.txt` has lines like `Torvalds, Linus`. Turn them into
   `Linus Torvalds` with **capture groups** → `q8`.
9. **(print)** In `paths.txt`, replace `/var/www/old` with `/srv/www/new`
   everywhere. Use a delimiter other than `/` → `q9`.
10. **(in place)** `dos.sh` has Windows line endings (`\r\n`), so
    `./dos.sh` fails with `bad interpreter`. Strip the `\r` with sed and
    make the script run.
11. **(print)** `cert.txt` contains one certificate block. Print **only**
    the lines from `-----BEGIN CERTIFICATE-----` to
    `-----END CERTIFICATE-----`, both included → `q11`.
12. **(print)** In `data.csv`, replace only the **second** comma of each
    line with `;` → `q12`.
13. **(print)** In `env.txt` (`key=value` lines), turn every **key** into
    UPPER case and leave the values alone → `q13`.
14. **(in place)** Replace `http://` with `https://` in **all** `.html`
    files in `site/`, with one command.
15. **(print)** Write a sed **script file** `cleanup.sed` with three
    commands: delete comment lines (`#`, possibly indented), delete blank
    lines, and replace every `localhost` with `db.internal`. Run it on
    `app.conf` with `sed -f` → `q15`.
16. **(in place)** `deploy/` has `.conf` files in several subdirectories.
    Replace `version=1` with `version=2` in **every** `.conf` file under
    `deploy/`, at any depth, with **one** `find` command that runs sed.
    Other files must not change.

When you are done: `kata check e8`. Stuck? `kata hint e8`.
