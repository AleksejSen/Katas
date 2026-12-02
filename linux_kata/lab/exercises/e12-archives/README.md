# Archives and compression: tar, gzip, xz, zip

**Scenario:** you are packaging an application for migration, restoring
a single config file from a backup someone sent you, and checking which of
two downloads is corrupt.

Practice files: `~/practice/e12/` · Answers: `~/answers/e12/`

Work in `~/practice/e12/`. Archives you create go there too.

---

## Tasks

Creating:

1. Create an **uncompressed** archive `project.tar` of the directory `project/`.
2. Create `project.tar.gz` (gzip) of `project/`, **excluding** the
   `project/logs` directory and every `*.tmp` file.
3. Create `project.tar.xz` (xz) of `project/` (everything).

Inspecting and extracting `received.tar.gz`:

4. Save the **list of its contents** (names only, as tar prints them) to `q4`.
5. Extract **only** `etc/app/app.conf` into the directory `restore/`
   (you get `restore/etc/app/app.conf`).
6. Extract **everything** into the directory `full/`.
7. Save the content of `etc/app/version` from the archive to `q7`
   **without extracting anything to disk** (print it to stdout).

gzip:

8. Compress `big.log` with gzip but **keep the original** file.
9. How many lines of `old.log.gz` contain `ERROR`? Count them **without
   decompressing** the file to disk → `q9`.
10. `a.tar.gz` and `b.tar.gz`: one of them is **corrupt**. **Test** them and
    save the name of the broken one to `q10`.

zip:

11. Create `docs.zip` containing the `docs/` directory **recursively**.
12. Save the **names** of the files inside `bundle.zip`, one per line,
    sorted, to `q12`.
13. Extract **only the `.csv` files** from `bundle.zip` into the directory
    `csv/`.

Updating:

14. **Append** the file `extra.txt` to `project.tar` (from task 1)
    without recreating the archive.

Pipes and comparing:

15. Copy the directory `project/` to `mirror/project/` with **two `tar`
    commands joined by a pipe**: one writes the archive to stdout, the
    other reads it from stdin inside `mirror/`. No archive file on disk.
    (This is how you copy a tree over `ssh`.)
16. `site-backup.tar` is a backup of `site/`. Since then one file in
    `site/` was changed. Let `tar` **compare** the archive with the disk
    and save the path of the changed file (as tar prints it) to `q16`.

When you are done: `kata check e12`. Stuck? `kata hint e12`.
