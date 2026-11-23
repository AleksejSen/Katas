# Git Kata: Basic Ignore
We'll work a bit with the `.gitignore` file in this kata.
In this file you can specify both file extensions and folder structures that you do not want Git to track.
You can still `git add` files and folder that are ignored in the `.gitignore` file.

We will also work with `git rm`, which is the Git remove command. `git rm` does just the same as removing a file from your working directory, and then staging that change by issuing a `git add filename` on the file that was just deleted.
Sometimes you add a file by accident that was not meant for Git e.g. binary files, class files etc.

If you want to signal to Git that a file needs to be removed from git, but still want it in your working directory, then use `git rm --cached` to issue a remove command on the staging area, but not in your working directory.

## Setup:

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task

1. Create a file with the name `foo.s`
2. What is the output of `git status`?
3. Create a `.gitignore` file in your working directory containing `*.s`
4. What is the output of `git status`?
5. Commit the `.gitignore` file
6. Commit `file1.txt`
7. Add `txt` files to `.gitignore` by adding a line in the file containing `*.txt`
8. What does `git status` tell us?
9. Change `file1.txt`
10. What does `git status` tell us? Why was the file tracked even though the `txt` extension is in the ignore file?
11. Make another text file `file2.txt` in the repository, what does `git status` look like now? Why is it not tracked?
12. Stage the removal of `file1.txt` with the command `git rm --cached`
13. What does `git status` say?
14. Create a new file called `file3.txt` and add the line `!file3.txt` to `.gitignore`. (See _note_ below)
15. What does `git status` say? Can you think of a use-case for keeping track of a file although the extension is ignored?

## Note
If you are using `zsh` instead of `bash`(default on Mac and some Linux') then `echo "!file3.txt" >> .gitignore` will fail because of shell expansion. Either use an editor to modify the file or escape the `!` e.g. `echo "\!file3.txt" >> .gitignore`

## Useful commands
- `git rm`
- `git add`
- `git commit`
- `git commit -m`
- `git rm --cached`

## Aliases
You can set up aliases as such:
`git config --global alias.lol 'log --oneline --graph --all'`
This might be useful to you.

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

Start inside `exercise/` after `source setup.sh`. The repo has no commits yet; `file1.txt` (content `hello`) is untracked on `master`.

1. Create an assembly file and look at the status:

   ```bash
   touch foo.s
   git status
   ```

   Both `file1.txt` and `foo.s` are untracked.

2. Ignore `*.s` files:

   ```bash
   echo '*.s' > .gitignore
   git status
   ```

   `foo.s` disappears from the list; `.gitignore` and `file1.txt` are untracked.

3. Commit `.gitignore`, then `file1.txt`:

   ```bash
   git add .gitignore
   git commit -m "Add .gitignore"
   git add file1.txt
   git commit -m "Add file1.txt"
   ```

4. Ignore text files and check the status:

   ```bash
   echo '*.txt' >> .gitignore
   git status
   ```

   Only `.gitignore` is shown as modified.

5. Change `file1.txt`:

   ```bash
   echo "world" >> file1.txt
   git status
   ```

   `file1.txt` is shown as modified: it is already tracked, so the ignore rule does not apply.

6. Create `file2.txt`:

   ```bash
   touch file2.txt
   git status
   git check-ignore -v file2.txt
   ```

   `file2.txt` is not listed: it is untracked and matches `*.txt`.

7. Stop tracking `file1.txt` but keep it on disk:

   ```bash
   git rm --cached file1.txt
   git status
   ls
   ```

   Status shows `deleted: file1.txt` under "Changes to be committed", yet `ls` still lists the file. Since it now matches `*.txt`, it is not shown as untracked.

8. Make an exception for `file3.txt`:

   ```bash
   touch file3.txt
   echo '!file3.txt' >> .gitignore   # in zsh: echo '\!file3.txt' or use an editor
   git status
   ```

   `file3.txt` shows up as untracked again, while `file2.txt` stays ignored.

</details>

