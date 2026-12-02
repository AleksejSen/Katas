# Basics: directories, files, permissions, globs, chaining

**Scenario:** before you script anything, you need the commands a script is
made of. Set up a small project tree, move files around, fix permissions,
pick files with globs and chain commands together.

Practice files: `~/practice/e01/` · Answers: `~/answers/e01/`

Tasks 1-7 change files; the checker looks at the result. Tasks 8-10 are
small scripts `qN.sh` (already there, empty) that the checker runs.

---

## Tasks

Run everything from `~/practice/e01/`.

1. Create this tree under `~/practice/e01/project/` with **one** `mkdir`
   command:
   ```
   project/
   ├── data/
   ├── logs/
   └── scripts/
   ```
2. Create `project/scripts/test.txt` containing exactly `Hello, Bash!`.
   **Copy** it to `project/data/`, then **move** the original to
   `project/logs/`. (`scripts/` ends up empty.)
3. Make `project/data/test.txt` **executable** for its owner (keep the other
   bits as they are). Then make `project/logs/test.txt` mode **`600`**.
4. In `project/logs/`, create `log1.txt` ... `log5.txt` with **one** command
   (brace expansion). Then save the output of a **glob** that lists only
   `log2.txt`, `log3.txt`, `log4.txt` to `~/answers/e01/q4`. Run the `ls`
   from inside `logs/` so the names have no directory.
5. `incoming/` holds a mix of files. Delete every file whose name ends in
   **`.tmp`** or starts with **`~`**, with one `rm` command. Keep the rest.
6. Run `mkdir project/data && echo created`, then
   `mkdir project/data || echo exists`. Save the **output of the second one**
   (the text printed on stdout) to `q6`. Then create
   `project/README` **only if** `project/scripts` is empty, in one line:
   `[ -z "$(ls -A project/scripts)" ] && ...`.
7. Make a **symbolic link** `latest.log` in `~/practice/e01/` pointing to
   `project/logs/log5.txt`.
8. `q8.sh` prints three lines: the **user name** (`whoami`), the **number of
   entries** in `incoming/` (after task 5), and the word `done`. Use command
   substitution or a pipe for the count.
9. `q9.sh` creates the directory given as its first argument (with parents,
   no error if it exists) and prints `ok` only if that worked, else `failed`.
   Use `&&` and `||`.
10. `q10.sh` prints the **absolute path** of the directory it is run from
    (`pwd`), then `cd`s into `project/logs` and prints `pwd` again.

When you are done: `kata check e1`. Stuck? `kata hint e1`.
