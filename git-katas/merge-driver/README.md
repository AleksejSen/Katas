# git-merge-driver

This repository contains a merge tool, in the shape of a shell script, that can handle merging conflicting `.tst` files.
It also contains a feature branch with conflicting changes made to a `.tst` file.
In this exercise, we will configure the git repository to always resolve merge conflicts in `.tst` files through the `merge-tst-files.sh` script.
We'll do this by setting up `merge-tst-files.sh` as a _merge driver_ for `.tst` files.

## Setup:

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## The task

1. Define the `merge-tst-files.sh` script as a merge driver in `.git/config`
2. Set the merge driver to be used for `.tst` files in `.gitattributes`
3. Add the `merge-tst-files.sh` script to PATH
4. Merge in the `feature/1` branch
5. Check the output to verify that the `merge-tst-files.sh` script was used to resolve the conflict.
6. Can you commit/push your merge driver configuration? If not, how else would you distribute it?

## Commands explained

| Command | Variants used here | What it does |
| --- | --- | --- |
| `git config` | `git config merge.tst.name "TST merge driver"`, `git config merge.tst.driver "merge-tst-files.sh %O %A %B"` | Writes settings into `.git/config` (use `--global` for `~/.gitconfig`). A `merge.<name>.driver` entry defines a custom merge driver called `<name>`. Git runs the command through the shell and replaces `%O` (ancestor/base version), `%A` (current version, *ours*) and `%B` (other version, *theirs*) with temporary file names. `%P` gives the real path of the file. |
| `.gitattributes` | `*.tst merge=tst` | Not a command but a file. Each line is `<pattern> <attribute>`. `merge=tst` tells Git to use the driver named `tst` for matching files. |
| `export PATH` | `export PATH="$PATH:$(pwd)"` | Shell command (not Git) that adds the current folder to the places the shell looks for programs, so Git can find `merge-tst-files.sh`. It only lasts for the current terminal session. |
| `git check-attr` | `git check-attr merge -- the-file.tst` | Shows which value an attribute has for a path. Handy to check that your `.gitattributes` pattern matches. |
| `git merge` | `git merge feature/1` | Combines another branch into the current one. For each file changed on both sides Git runs a three-way merge, using your driver for `.tst` files. If the driver exits with `0` the file is considered resolved and Git creates the merge commit. A non-zero exit leaves the file conflicted. |
| `git log` | `git log --oneline --graph --all` | Shows the two branches before the merge and the merge commit with two parents afterwards. |
| `git branch` / `git switch` | `git branch -a`, `git switch feature/1` | List branches / move `HEAD` to another branch. Setup uses the older `git checkout -b feature/1 HEAD~1` to create `feature/1` from the parent commit. |
| `git show` | `git show feature/1:the-file.tst` | Prints a file as it is in a given commit, without checking it out. |
| `git reset` | `git reset --hard ORIG_HEAD` | Undo the merge commit to try again. `ORIG_HEAD` points to where `HEAD` was before the merge. `--hard` also resets the staging area and working directory. |

## Concepts

- **Three-way merge**: When both branches changed a file, Git compares three versions: the common ancestor (`%O`), ours (`%A`) and theirs (`%B`). The default text driver merges line by line and writes conflict markers when it cannot decide.
- **Custom merge drivers**: For file types that a line-based merge handles badly (generated files, lock files, special formats), you can plug in your own program. Git calls it with the three versions, and the program must write the result into the `%A` file and exit `0` for success.
- **Configuration vs. attributes**: The *driver definition* (what command to run) lives in Git config, which is **not** versioned or pushed. The *mapping* (which files use it) lives in `.gitattributes`, which **can** be committed and shared.
- **Built-in merge attribute values**: `merge=text` (default), `merge=binary` (always conflict, keep ours in the working tree) and `merge=union` (keep lines from both sides, no markers) work without any configuration.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

After `source setup.sh` you are in `merge-driver/exercise` on `master`.

1. Inspect the starting point:

   ```bash
   git log --oneline --graph --all
   cat the-file.tst                    # [P R E S E R V A T I O N]
   git show feature/1:the-file.tst     # [R U I N]
   ```

   Both branches start from `Add merge-tst-files.sh` and change the same line of `the-file.tst`, so a normal merge would conflict.

2. Define the merge driver in `.git/config`:

   ```bash
   git config merge.tst.name "TST merge driver"
   git config merge.tst.driver "merge-tst-files.sh %O %A %B"
   cat .git/config                     # a new [merge "tst"] section
   ```

   The script writes its result into its 2nd argument, which is `%A`. That is exactly the file Git reads back as the merge result.

3. Use the driver for `.tst` files:

   ```bash
   echo '*.tst merge=tst' > .gitattributes
   git check-attr merge -- the-file.tst   # the-file.tst: merge: tst
   ```

4. Make the script findable:

   ```bash
   export PATH="$PATH:$(pwd)"
   which merge-tst-files.sh
   ```

   (Alternatively, use a path in the config: `git config merge.tst.driver "./merge-tst-files.sh %O %A %B"`. Git runs drivers from the top of the repository.)

5. Merge:

   ```bash
   git merge feature/1
   ```

   You should see the `TST merge tool called` banner and a progress bar, then `Merge made by the 'ort' strategy.` (Git may open an editor for the merge message, just save and close.)

6. Check the result:

   ```bash
   cat the-file.tst                   # [H A R M O N Y]
   git log --oneline --graph          # a merge commit joining both branches
   git status                         # .gitattributes is still untracked
   ```

7. Share what can be shared:

   ```bash
   git add .gitattributes
   git commit -m "Use tst merge driver for .tst files"
   ```

   The `[merge "tst"]` section in `.git/config` cannot be committed. To distribute it, ask everyone to run the `git config` command, provide a setup script, or commit a config file (e.g. `.gitconfig-project`) and have people run `git config include.path ../.gitconfig-project`.

</details>

## Real-world use

- Custom merge drivers are useful for files like changelogs, lock files, translation files or generated metadata where a smart tool can merge better than line-by-line text merging.
- `merge=union` in `.gitattributes` is a simple built-in option for files where "keep both sides' lines" is always right (e.g. a list of entries).
- Remember the driver runs arbitrary code during merges. Only configure drivers you trust, and note that hosting platforms (GitHub/GitLab merge buttons) ignore your local driver.
