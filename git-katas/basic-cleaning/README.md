# Git Kata: Basic cleaning

## Setup:

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task
You are working on a project that involves generated files.  Say you are compiling C files into object files. Before checking out a new branch you want to start clean

1. Explore the directory with `ls -R`. There is a lot going on.  Code files, temp files, object files,..  Let's clean up!
2. Just to be safe, do a dry run and execute the clean command with the ` -n` option
3. Oh noes!  there's a `.c` file that would have been deleted!
4. Add `src/mylib.c` to the staging area. don't commit it.
5. Run the clean command with the ` -n` option. Notice that mylib.c will not be deleted. Also notice that the files in the obj directory are not listed
6. Run the clean command with the ` -n -d ` option.
7. Looks good! clean the repo ` -f -d `

## Useful commands
- `git clean -n`
- `git add`
- `git clean -n -d`
- `git clean -f -d`

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

1. Explore what is there:

   ```bash
   ls -R
   git status
   ```

   Committed: `README.txt`, `src/myapp.c`, `src/myapp.h`. Untracked: `README.txt~`, `src/myapp.c~`, `src/oldfile.c~`, `src/mylib.c` and the whole `obj/` directory.

2. Dry run:

   ```bash
   git clean -n
   ```

   Lists `README.txt~`, `src/myapp.c~`, `src/mylib.c` and `src/oldfile.c~`. Oh noes, `src/mylib.c` is real code! Notice that nothing in `obj/` is listed.

3. Protect `src/mylib.c` by staging it (do not commit):

   ```bash
   git add src/mylib.c
   git clean -n
   ```

   `src/mylib.c` is no longer listed; the `~` backup files still are.

4. Include untracked directories in the dry run:

   ```bash
   git clean -n -d
   ```

   Now `obj/` is listed as well.

5. Clean for real:

   ```bash
   git clean -f -d
   ls -R
   git status
   ```

   The backup files and `obj/` are gone. `git status` shows only `src/mylib.c` as a new file to be committed.

</details>

