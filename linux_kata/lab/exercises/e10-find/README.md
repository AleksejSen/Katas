# find: locate files by name, type, size, age, owner and permissions

**Scenario:** `~/practice/e10/project` is a messy application directory
that grew for years. Before migrating it you need inventories: old files,
big files, empty files, world-writable files, files not owned by the app
user, broken links. Then you clean up.

Practice files: `~/practice/e10/` · Answers: `~/answers/e10/`

Run every command **from `~/practice/e10`** and search `project`, so paths
look like `project/logs/app.log`. Save path lists **sorted** (`| sort`).

---

## Tasks

1. All files ending in `.log` → `q1`.
2. All files named `readme` in **any letter case** (README, Readme.md,
   readme.txt ...) → `q2`.
3. All **directories** named `cache` → `q3`.
4. All files **larger than 1 MiB** → `q4`.
5. All **regular files** last modified **more than 30 days ago** → `q5`.
6. All **regular files** modified in the **last 2 days** → `q6`.
   (Directories change too when you add or delete files in them.)
7. All **empty** files **and** empty directories → `q7`.
8. All **world-writable** regular files (others have `w`) → `q8`.
9. All files and directories **not owned by `student`** → `q9`.
10. **Delete** every `*.bak` file under `project` using `find` itself
    (no `rm`, no `xargs`).
11. The **total size in bytes** of all `.log` files → `q11` (just the number).
12. Make every `*.sh` file under `project` **executable** with **one**
    `find ... -exec` command.
13. All **broken symbolic links** → `q13`.
14. Among the **`.conf`** files only, which ones contain the word
    `SECRET`? Combine `find` with `grep` → `q14`.
15. The **3 largest files** as `size path` lines (size in bytes), largest
    first → `q15`.
16. The **regular files directly inside** `project/`, not in any
    subdirectory → `q16`.
17. All `.py` files, but **skip** the third-party code under
    `project/vendor` completely: `find` must not even descend into it
    → `q17`.
18. All files with the **setuid** bit → `q18`.

When you are done: `kata check e10`. Stuck? `kata hint e10`.
