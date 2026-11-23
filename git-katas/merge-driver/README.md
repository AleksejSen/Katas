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

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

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

