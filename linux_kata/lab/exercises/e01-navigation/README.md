# Navigation: find your way around the filesystem

**Scenario:** you've just logged into a server you've never seen before. A
previous admin left an application tree under `~/practice/e01/`. Find
your way around it using only `cd`, `pwd`, `ls`, `tree` and friends.

Practice files: `~/practice/e01/` · Answers: `~/answers/e01/`

Save **the output of a command** as the answer, for example:

```bash
cd ~/practice/e01/srv && pwd > ~/answers/e01/q1
```

---

## Warm-up (not checked)

```bash
pwd; cd; cd /; cd ~; cd -; cd ..; ls; ls -l; ls -la; ls -lh; ls -lt
tree -L 2 ~/practice/e01
```

## Tasks

1. **Find the treasure.** Somewhere under `~/practice/e01/srv` there is a
   file called `treasure.txt`. `cd` your way to it with `ls` and `Tab`, not
   `find`. Then save the absolute path of **the directory it is in**
   (`pwd`) to `q1`.
2. Save the list of **all** entries in `~/practice/e01/project`, including
   hidden ones but without `.` and `..`, one per line, to `q2`.
3. In `~/practice/e01/srv/app/shared/logs`, which file was **modified most
   recently**? Save just its name to `q3`.
4. In `~/practice/e01/data`, which file is the **largest**? Save just its
   name to `q4`.
5. How many **directories** (not files, not symlinks) are directly in
   `/etc`? Save the number to `q5`.
6. You are in `~/practice/e01/srv/app/releases/v2`. Write the shortest
   **relative** path to `~/practice/e01/srv/app/shared/config` into `q6`.
7. Save the **inode number** of `~/practice/e01/data/big.dat` to `q7`.
8. `~/practice/e01/srv/app/current` is a symbolic link. Save the **target**
   it points to (as written in the link) to `q8`.
9. How many **regular files** are there in `~/practice/e01/srv`, counting
   all subdirectories? Hidden files count too. Save the number to `q9`.
10. Create `~/practice/e01/sandbox/a/b/c` **with one command**, and an empty
    file `here` inside `c`.
11. **Directory stack.** `cd ~/practice/e01/data`. Then use `pushd` to go
    to `../srv/app/shared/config`, and `pushd` again to `../logs`. Save the
    numbered stack (`dirs` with the option that numbers the entries) to
    `q11`. Then `popd` twice: where are you?
12. `~/practice/e01/srv/app/current/bin/start` goes through a symlink.
    Save the **absolute path without any symlinks** of that file to `q12`.

When you are done: `kata check e1`. Stuck? `kata hint e1`.
