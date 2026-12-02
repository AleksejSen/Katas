# File operations: create, copy, move, link and delete

**Scenario:** a colleague's download folder ended up on the server. Tidy it
up. Everything happens inside `~/practice/e02/`. Start with
`cd ~/practice/e02 && ls -la inbox`.

Practice files: `~/practice/e02/` · Answers: `~/answers/e02/`

All paths below are relative to `~/practice/e02/`.

---

## Tasks

1. Create a directory `workspace/` with an empty file `notes.txt` and the
   files `log1.txt` to `log5.txt` in it. Use **brace expansion** for the logs.
2. Create `photos/` and **copy** every `.jpg` file from `inbox/` into it.
   The originals stay in `inbox/`.
3. Copy the whole directory `inbox/old_project` to `backup/old_project`.
   **Keep the timestamps and permissions** of the files.
4. **Rename** `inbox/notes.md` to `inbox/meeting-notes.md`.
5. Create `reports/` and **move** every `inbox/report-*.txt` file into it.
6. **Delete** the directory `inbox/tmp` and everything in it.
7. Someone created a file literally named `-dangerous` in `inbox/`.
   **Delete it** (and only it).
8. Rename `inbox/my file with spaces.txt` to `inbox/my_file.txt`.
9. Create `script.sh` containing the line `echo Hello`. Give it
   permissions so that **only the owner** can read, write and execute it.
   Run it with `./script.sh`.
10. `original.txt` exists. Create a **hard link** `hard.txt` and a
    **symbolic link** `soft.txt`, both pointing to it.
11. Create `greeting.txt` with exactly two lines, `Hello` and `World`, using
    one command. Then **append** a third line `!` with a second command.
12. What kind of file is `/dev/null`? Save the output of a command that
    tells you to `~/answers/e02/q12`.
13. How many hard links does `original.txt` have now? Save the number to
    `~/answers/e02/q13`.
14. `batch/` holds files that need renaming in bulk. Use a `for` loop, not
    one `mv` per file, to change the extension of every `.txt` file there to
    `.bak` (`draft1.txt` becomes `draft1.bak`).
15. With another loop, replace every space in the file names in `batch/`
    with an underscore (`summer trip.png` becomes `summer_trip.png`).
16. With a third loop, rename every `IMG_*` file in `batch/` so the prefix
    `IMG_` becomes `photo_` (`IMG_0001.jpg` becomes `photo_0001.jpg`).

When you are done: `kata check e2`. Stuck? `kata hint e2`.
