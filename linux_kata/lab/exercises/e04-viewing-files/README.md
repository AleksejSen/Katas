# Viewing files: cat, less, head, tail, wc and friends

**Scenario:** an application misbehaves. Its logs and config are in
`~/practice/e04/`. Read them efficiently: the first lines, the last lines,
a range in the middle, a live log, invisible characters, a binary blob,
and what changed between two versions.

Practice files: `~/practice/e04/` · Answers: `~/answers/e04/`

Save **command output** as the answer, e.g. `head -n 3 app.log > ~/answers/e04/q1`.

---

## Tasks

All files are in `~/practice/e04/`.

1. Save the **first 15 lines** of `app.log` to `q1`.
2. Save the **last 5 lines** of `app.log` to `q2`.
3. Save **lines 100 to 110** (inclusive, 11 lines) of `app.log` to `q3`.
4. Save everything **from line 995 to the end** of `app.log` to `q4`.
5. How many **lines** does `app.log` have? Save **just the number** to `q5`.
6. How many **bytes** is `app.log`? Just the number, to `q6`.
7. Open `app.log` in **`less`**, search for `checksum mismatch` and find
   its **line number** (`less -N`, or press `=`). Save the number to `q7`.
8. Save the **first 3 lines** of `app.log` **in reverse order** (last line
   of the file first) to `q8`.
9. `config.ini` contains one **TAB** character where everything else uses
   spaces, and that breaks the parser. On which line is it? Show the
   invisible characters, then save the line number to `q9`.
10. `firmware.bin` is a binary file. Somewhere inside it there is a text
    `FWVER=...`. Save the version (the part after `=`) to `q10`.
11. `logs/` contains several `.log` files. Save the **total** number of lines
    across all of them to `q11`.
12. `live.log` is being written to **right now**. Follow it with `tail -f`.
    Every few seconds an `ALERT` line with a code appears. Save the code
    to `q12`. Stop following with `Ctrl+C`.
13. `config.ini.bak` is yesterday's version of `config.ini`. Save the
    differences in **unified** format (`---`/`+++` headers, `-`/`+` lines),
    old file first, to `q13`.
14. `downloads/` contains three files and a `SHA256SUMS` list. One file
    is corrupt. **Verify** them against the list and save the name of the
    broken file to `q14`.
15. `a.bin` and `b.bin` are binary files that differ somewhere. At which
    **byte** (as `cmp` counts) do they first differ? → `q15`.
16. `users-2023.txt` and `users-2024.txt` are sorted user lists. Which users
    are in 2023 but **no longer** in 2024? → `q16`.
17. `site-old/` and `site-new/` are two versions of a website. With **one**
    command, list which files **differ** and which exist **only** in one
    of them (no content, just the summary) → `q17`.

When you are done: `kata check e4`. Stuck? `kata hint e4`.
