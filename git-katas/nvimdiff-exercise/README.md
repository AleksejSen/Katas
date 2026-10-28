# Git Kata: nvimdiff Merge Conflict Resolution

## Setup:

1. Run `source setup.sh`

You need [Neovim](https://neovim.io/) (`nvim`) and Git 2.37 or newer (for the `layout` option used below).

## The task

In this kata you practise reviewing changes and resolving conflicts with **nvimdiff**, the Neovim diff mode that Git can start for you through `git difftool` and `git mergetool`.

The scenario is a small restaurant repository:

```
* Remove specials, they are now on the menu     (feature-chocolate)
* Chocolate everything                          (feature-chocolate)
| * Strawberry season                           (master, feature-strawberry)
|/
| * Serve coffee with dessert                   (feature-vanilla)
| * Use real vanilla beans                      (feature-vanilla)
|/
* Initial menu
```

- `master` already contains **your** work from `feature-strawberry`.
- `feature-chocolate` is a colleague's work that changes the same lines.
- `feature-vanilla` is an older branch that must be rebased on top of the new `master` at the end.

The kata has four parts:

1. Configure Git to use nvimdiff.
2. Review the differences with `git difftool` **before** merging.
3. Merge `feature-chocolate` and resolve every conflict with `git mergetool`.
4. Rebase `feature-vanilla` onto `master` and resolve conflicts commit by commit.

When you are done, run `./verify.sh` from the kata folder (not from inside `exercise/`) to check your result.

---

## Part 1: Configure nvimdiff

Run these inside the `exercise` folder. Without `--global` the settings only apply to this repository, which is a safe way to try them out. Add `--global` once you want them everywhere.

```bash
git config merge.tool nvimdiff          # what `git mergetool` starts
git config diff.tool nvimdiff           # what `git difftool` starts
git config mergetool.prompt false       # don't ask "Hit return to start merge resolution tool"
git config difftool.prompt false        # same for difftool
git config mergetool.keepBackup false   # don't leave *.orig files behind
git config merge.conflictStyle zdiff3   # also show the BASE version inside conflict markers
```

What each setting does:

| Setting | Effect |
| --- | --- |
| `merge.tool` / `diff.tool` | Picks the tool. `nvimdiff` is built in to Git, so you don't need to write a `cmd` yourself. Run `git mergetool --tool-help` to list all known tools. |
| `mergetool.prompt` / `difftool.prompt` | Stops Git asking before it opens each file. |
| `mergetool.keepBackup` | By default Git saves the conflicted file as `file.txt.orig`. Those backups end up as untracked clutter. |
| `merge.conflictStyle zdiff3` | Adds a `\|\|\|\|\|\|\| base` section to the conflict markers, so you can see what the line looked like **before** either side changed it. Useful even when you don't use a merge tool. |

You can try a tool once without configuring it: `git mergetool --tool=nvimdiff` or `git difftool --tool=nvimdiff`.

### Choosing a window layout

`nvimdiff` comes in several layouts. You can choose a variant by name:

| Tool name | Windows |
| --- | --- |
| `nvimdiff` | `LOCAL`, `BASE`, `REMOTE` across the top and `MERGED` across the bottom (default) |
| `nvimdiff1` | Only `LOCAL` and `REMOTE`; you edit `LOCAL` |
| `nvimdiff2` | `LOCAL`, `MERGED`, `REMOTE` side by side |
| `nvimdiff3` | Only `MERGED` (the file with conflict markers) |

You can also write your own layout. `,` makes a vertical split, `/` makes a horizontal split, and `+` opens a new tab:

```bash
# Default layout in tab 1, plus a full-screen MERGED in tab 2
git config mergetool.nvimdiff.layout "LOCAL,BASE,REMOTE / MERGED + MERGED"
```

`git help mergetool` documents the full syntax in the *BACKEND SPECIFIC HINTS* section.

### The four versions of a conflicted file

| Name | Buffer # | Content during a **merge** (`git merge feature-chocolate` on master) |
| --- | --- | --- |
| `LOCAL` | 1 | The version on the branch you are on (`HEAD` = master = your strawberry work) |
| `BASE` | 2 | The common ancestor (`git merge-base master feature-chocolate`) |
| `REMOTE` | 3 | The version on the branch you are merging in (`feature-chocolate`) |
| `MERGED` | 4 | The real file in your working tree, with conflict markers. **This is the only file that gets saved.** |

`BASE` is what makes a three-way merge possible. If a line differs between `LOCAL` and `REMOTE`, `BASE` tells you **who changed it**:

- `LOCAL` == `BASE` → only the other side changed it → take `REMOTE`.
- `REMOTE` == `BASE` → only you changed it → take `LOCAL`.
- Both differ from `BASE` → a real conflict. You have to decide.

---

## Part 2: Review before you merge (`git difftool`)

Before you merge, look at what is coming in. `git difftool` takes the same arguments as `git diff`, but opens each changed file in nvimdiff with the two versions side by side.

1. What did your colleague change compared to the common ancestor?

   ```bash
   git difftool master...feature-chocolate
   ```

   Three dots (`A...B`) mean "changes on B since it split off from A". This is what a merge would bring in.

2. How do the two branch tips differ right now?

   ```bash
   git difftool master feature-chocolate
   ```

   Two refs (or `A..B`) compare the two snapshots directly, so your own changes also show up (reversed).

3. Only look at one file:

   ```bash
   git difftool master...feature-chocolate -- dessert.txt
   ```

4. Open all changed files at once instead of one after another:

   ```bash
   git difftool --dir-diff master...feature-chocolate
   ```

   With `--dir-diff` Git copies both versions into temporary folders and opens nvimdiff on the two folders.

5. See only the names and the type of each change, without opening a tool:

   ```bash
   git diff --name-status master...feature-chocolate
   ```

   Note the `D specials.txt`: your colleague **deleted** a file that you **modified**. This will cause a special conflict.

Moving around in a two-way diff:

| Key / command | Action |
| --- | --- |
| `]c` / `[c` | Jump to the next / previous change |
| `Ctrl-w w`, `Ctrl-w h` / `Ctrl-w l` | Switch windows (next / left / right) |
| `zo` / `zc` / `zR` / `zM` | Open fold / close fold / open all / close all unchanged lines |
| `:diffupdate` | Re-scan the files if the highlighting gets out of date |
| `:qa` | Close nvim. Git then opens the next file. |
| `:cq` | Quit with an error. This aborts the **whole** `git difftool` run. |

---

## Part 3: Merge and resolve with `git mergetool`

### 3.1 Start the merge

```bash
git merge feature-chocolate
```

Git merges everything it can and stops at the rest:

```
CONFLICT (content): Merge conflict in dessert.txt
CONFLICT (content): Merge conflict in ingredients.txt
CONFLICT (content): Merge conflict in menu.txt
CONFLICT (modify/delete): specials.txt deleted in feature-chocolate and modified in HEAD.
```

### 3.2 Look at the conflicts first

```bash
git status                             # "both modified" and "deleted by them"
git diff --name-only --diff-filter=U   # just the names of unmerged files
git diff                               # combined diff of all conflicts
git log --merge --oneline              # commits on either side that touched the conflicted files
cat dessert.txt                        # the raw conflict markers
```

With `zdiff3` a conflict in the file looks like this:

```
<<<<<<< HEAD
Flavor: Strawberry
||||||| 7c1d2e3
Flavor: Vanilla
=======
Flavor: Chocolate
>>>>>>> feature-chocolate
```

Here is what to expect. Not every difference is a conflict:

| File | Conflicts | What is going on |
| --- | --- | --- |
| `dessert.txt` | 3 | `Flavor`, `Topping`/`Sauce`, `Container`. `Portion: Large` (yours only) and `Price: 4 EUR` (theirs only) were **merged automatically**. |
| `menu.txt` | 2 | `Main` and `Drink`. `Appetizer: Bruschetta` was merged automatically. |
| `ingredients.txt` | 1 | Both sides **appended** lines at the end of the file. |
| `specials.txt` | modify/delete | You added a line and they deleted the file. There are no markers. You must choose to keep or delete the file. |

### 3.3 Resolve with nvimdiff

```bash
git mergetool                  # go through every unmerged file
git mergetool dessert.txt      # or resolve a single file
```

For each file Git opens the four windows. Your cursor starts in **MERGED** at the bottom. The standard workflow is:

1. Press `]c` to jump to the next conflict.
2. Look at `LOCAL`, `BASE` and `REMOTE` above it and decide what the result should be.
3. Pull a version into `MERGED`:
   - `:diffget LOCAL` (or `:diffget 1`): use your version of this hunk.
   - `:diffget REMOTE` (or `:diffget 3`): use their version.
   - `:diffget BASE` (or `:diffget 2`): go back to the original.
   - To keep **both**, edit `MERGED` by hand: delete only the marker lines (`<<<<<<<`, `|||||||` and the base lines below it, `=======`, `>>>>>>>`) with `dd`, and keep the content lines in the order you want.
4. Use `u` to undo if you picked the wrong one. `:diffupdate` refreshes the highlighting.
5. Repeat until no conflict markers are left. `/<<<<<<<` searches for any you missed.
6. `:wqa` saves `MERGED`, closes everything, and moves on to the next file.

To give up on a file, use `:cq`. Git treats the file as **still unresolved** and asks whether to continue with the other files. Run `git mergetool` again later to come back to it.

> **Why not `do` / `dp`?** In plain `nvim -d a b` with two windows, `do` ("diff obtain") and `dp` ("diff put") are the quickest way to move a hunk. With four windows Neovim cannot know which window you mean and answers *"More than two buffers in diff mode, don't know which one to use"*. Name the buffer instead: `:diffget LOCAL`, or from the `REMOTE` window `:diffput 4` (buffer 4 is `MERGED`). With the two-window layout `nvimdiff1`, `do`/`dp` work again.

Useful commands in the merge window:

| Command | Action |
| --- | --- |
| `]c` / `[c` | Next / previous difference |
| `:diffget LOCAL` / `:diffget REMOTE` / `:diffget BASE` | Take the hunk under the cursor from that version (a unique part of the buffer name is enough) |
| `:diffget 1` / `2` / `3` | Same, by buffer number |
| `:diffput 4` | From `LOCAL`/`BASE`/`REMOTE`, push the hunk under the cursor into `MERGED` |
| `:1,$diffget REMOTE` | Take a range (here: the whole file) from `REMOTE` |
| `:ls` | List the buffers and their numbers |
| `Ctrl-w j` / `Ctrl-w k` | Move down to `MERGED` / up to the top row |
| `Ctrl-w =` | Make all windows the same size again |
| `:diffupdate` | Recalculate the diff after manual edits |
| `:wqa` | Save and mark the file resolved |
| `:cq` | Leave the file unresolved |

### 3.4 Exercises for each file

**dessert.txt: use BASE to make decisions**

- `Flavor`: both sides changed it. Pick one (`:diffget LOCAL` or `:diffget REMOTE`), or type a combination such as `Flavor: Strawberry & Chocolate`.
- `Sauce` / `Topping`: Git put these two lines in **one** conflict because they are next to each other. Look at `BASE`: `Sauce` was `None` and only `feature-chocolate` changed it to `Fudge`. A good resolution keeps `Sauce: Fudge` and decides `Topping` separately. One `:diffget` takes the whole hunk, so take `REMOTE` and then edit the `Topping` line by hand.
- `Container`: pick `Cup` or `Bowl`.
- Check that the merged file still has `Portion: Large` **and** `Price: 4 EUR`. Git merged those without asking you.

**menu.txt: two independent conflicts in one file**

- Use `]c` to move between the two hunks and resolve each one on its own.
- Keep **both** mains: edit the conflict so it reads `Main: Steak` and `Main: Pizza` on separate lines.

**ingredients.txt: both sides added lines**

- When both sides add lines at the same place, the answer is almost always "keep both". Remove the markers and keep all four new ingredients.

**specials.txt: modify/delete conflict**

`git mergetool` does not open nvimdiff for this file. It asks:

```
Deleted merge conflict for 'specials.txt':
  {local}: modified file
  {remote}: deleted
Use (m)odified or (d)eleted file, or (a)bort?
```

Answer `m` to keep your version or `d` to accept the deletion. Without mergetool you do the same with `git add specials.txt` or `git rm specials.txt`.

### 3.5 Finish the merge

```bash
git status                # no "Unmerged paths" left
git diff --cached         # what the merge commit will contain, compared to master
git commit                # Git suggests "Merge branch 'feature-chocolate'"
git log --oneline --graph --all
git show --cc HEAD        # how the merge result differs from both parents
```

`git mergetool` runs `git add` for every file you saved with `:wqa`, so you usually don't need to stage anything yourself.

### 3.6 Made a mess? Start over

| Command | What it does |
| --- | --- |
| `git checkout -m dessert.txt` | Recreate the conflict markers in **one** file (your edits to it are lost) |
| `git checkout --ours dessert.txt` | Use the **whole** file from `HEAD`. Careful: this also throws away the clean changes from the other side, such as `Price: 4 EUR`. |
| `git checkout --theirs dessert.txt` | Use the **whole** file from the branch being merged. This drops `Portion: Large`. |
| `git merge --abort` | Cancel the whole merge and go back to the state before `git merge` |
| `git reset --hard ORIG_HEAD` | Undo a merge you already **committed** |

---

## Part 4: Rebase with conflicts

`feature-vanilla` started from `Initial menu` and has two commits. Each one conflicts with the new `master`.

```bash
git switch feature-vanilla
git rebase master
```

A rebase replays your commits one at a time, so it can stop **once per commit**:

```
CONFLICT (content): Merge conflict in dessert.txt
error: could not apply 8309a5d... Use real vanilla beans
```

The loop is:

```bash
git status                # shows which commit is being replayed and the unmerged files
git mergetool             # resolve with nvimdiff, :wqa
git rebase --continue     # commit the result and replay the next commit
# ...repeat until "Successfully rebased"
```

> **LOCAL and REMOTE swap meaning during a rebase.**
>
> | | During `git merge` | During `git rebase` |
> | --- | --- | --- |
> | `LOCAL` / `--ours` / `HEAD` | your branch | `master` plus the commits replayed so far |
> | `REMOTE` / `--theirs` | the branch being merged in | **your** commit being replayed (`feature-vanilla`) |
>
> A rebase checks out `master` and applies your commits on top of it, so in the rebase "ours" is the upstream. To keep your own change during a rebase, use `:diffget REMOTE`.

What to do at each stop:

1. **"Use real vanilla beans"** conflicts with `Flavor` in `dessert.txt`. Choose the flavor you want on the branch.
2. **"Serve coffee with dessert"** conflicts with `Drink` in `menu.txt`. Keep the drink from master and also add `Drink: Coffee`.

Other rebase commands:

| Command | When to use it |
| --- | --- |
| `git rebase --continue` | After resolving (and `git add`, which mergetool does for you) |
| `git rebase --skip` | Drop the current commit completely, for example when master already contains the same change |
| `git rebase --abort` | Go back to how the branch was before `git rebase` |
| `git log --oneline --graph --all` | Afterwards, check that `feature-vanilla` now sits on top of the merge commit and has no merge commits of its own |

The same `git mergetool` workflow also works for conflicts from `git cherry-pick`, `git revert`, `git stash pop` and `git pull`.

---

## Verify

```bash
cd ..          # back to the kata folder
./verify.sh
```

The script checks that:

- the merge is committed and has no conflict markers left;
- the automatic changes (`Portion: Large` and `Price: 4 EUR`) survived;
- `Sauce: Fudge` was kept (the BASE lesson) and all four new ingredients are present;
- `feature-vanilla` is rebased on `master` with no merge commits;
- no `*.orig` files are left behind.

## Extra challenges

1. Run `source setup.sh` again and solve Part 3 with the `nvimdiff2` layout (`git mergetool -t nvimdiff2`). Then do it with `nvimdiff3`, which shows only the file with the markers. Which do you prefer?
2. Resolve `dessert.txt` without a merge tool. Edit the `zdiff3` markers in a normal editor and use the `|||||||` section to decide each hunk.
3. Turn on `git config rerere.enabled true`, finish the merge, then `git reset --hard ORIG_HEAD` and merge again. Git now remembers your resolutions and reapplies them (`git rerere diff` shows them).
4. Set `git config mergetool.hideResolved true` and run mergetool again. `LOCAL` and `REMOTE` now show only the conflicting parts, which makes larger files easier to read.

## Relevant commands

- `git config merge.tool nvimdiff` / `git config diff.tool nvimdiff`: choose the tool
- `git config mergetool.nvimdiff.layout "..."`: customise the window layout
- `git config merge.conflictStyle zdiff3`: show BASE inside conflict markers
- `git difftool [--dir-diff] A...B [-- path]`: review changes in nvimdiff
- `git diff --name-status`, `git diff --name-only --diff-filter=U`: list changed / unmerged files
- `git merge`, `git merge --abort`: start / cancel a merge
- `git mergetool [file]`, `git mergetool --tool-help`: resolve conflicts / list tools
- `git log --merge`: commits involved in the conflict
- `git checkout -m | --ours | --theirs <file>`: recreate markers / take one side completely
- `git rebase`, `git rebase --continue | --skip | --abort`: replay commits and handle conflicts
- `git show --cc HEAD`, `git log --oneline --graph --all`: inspect the result

## Commands explained

The parts above already explain the commands in detail. This is a short summary of what each one does to your repository.

| Command | What it does |
| --- | --- |
| `git config <key> <value>` | Writes a setting to `.git/config` (this repo) or `~/.gitconfig` with `--global`. Example: `git config merge.tool nvimdiff`. Changes nothing in history or files. |
| `git difftool A...B [-- path]` | Same as `git diff`, but opens each file pair in a tool. Read only: no changes to working directory, index or history. Example: `git difftool master...feature-chocolate -- menu.txt`. |
| `git diff --name-status A...B` | Lists changed files with a letter: `M` modified, `A` added, `D` deleted. Read only. |
| `git merge <branch>` | Creates a merge commit joining `<branch>` into the current branch. On conflicts it stops **before** committing: clean changes are staged, conflicted files are left with markers in the working directory and as "unmerged" entries (stages 1/2/3 = base/ours/theirs) in the index. `MERGE_HEAD` records what is being merged. |
| `git mergetool [file]` | Opens each unmerged file in the configured tool. After you save and quit successfully, it runs `git add` on the file (marks it resolved). |
| `git status` | Shows `both modified`, `deleted by them` etc. during a merge or rebase, and which step of a rebase you are in. |
| `git diff --name-only --diff-filter=U` | Lists only unmerged (conflicted) paths. |
| `git log --merge` | During a conflict, shows only commits from either side that touched the conflicted files. |
| `git checkout -m / --ours / --theirs <file>` | Recreates the conflict markers in a file, or replaces the file completely with one side. Newer equivalent: `git restore --merge` / `--ours` / `--theirs <file>`. Overwrites the working-directory file. |
| `git add` / `git rm` | Marks a conflicted file as resolved (keep it / delete it). Used for `specials.txt`. |
| `git commit` | Finishes the merge. The new commit has two parents (`HEAD` and `MERGE_HEAD`). |
| `git merge --abort` | Throws away the merge in progress and restores the state before `git merge`. |
| `git reset --hard ORIG_HEAD` | Moves the branch back to before the last merge/rebase and resets index and working directory. Destroys uncommitted work. |
| `git switch <branch>` | Moves `HEAD` to another branch (older form: `git checkout <branch>`). |
| `git rebase master` | Replays the current branch's commits one by one on top of `master`, creating **new** commits. Stops at each conflicting commit. |
| `git rebase --continue / --skip / --abort` | Commit the resolved step and go on / drop this commit / return to the original branch state. |
| `git show --cc HEAD` | Shows a merge commit as a *combined diff*: only lines that differ from both parents, i.e. how the conflicts were resolved. |
| `git log --oneline --graph --all` | Draws the commit graph of all branches. |

## Concepts

- **Three-way merge and BASE**: Git compares both sides with their common ancestor (`git merge-base`). A change made on only one side is taken automatically; only lines changed differently on both sides become conflicts. That is why `Portion: Large` and `Price: 4 EUR` merge silently.
- **Conflict state lives in the index**: An unmerged file has up to three entries in the index (base, ours, theirs; see `git ls-files -u`). Resolving means replacing them with one normal entry, which is what `git add`/`git rm` (or mergetool) do.
- **Merge vs. rebase**: A merge resolves everything once and records a merge commit with two parents. A rebase rewrites your branch as new commits on top of the target, so you may resolve conflicts once per commit, and the result is a linear history.
- **ours/theirs swap during rebase**: During a rebase `HEAD`/`LOCAL`/`--ours` is the branch you rebase *onto* and `REMOTE`/`--theirs` is *your* commit being replayed.
- **Modify/delete conflicts**: When one side edits a file and the other deletes it there are no markers; you resolve by choosing to keep (`git add`) or delete (`git rm`) the file.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

After `source setup.sh` you are in `nvimdiff-exercise/exercise` on `master` (which equals `feature-strawberry`).

1. Configure the tools:

   ```bash
   git config merge.tool nvimdiff
   git config diff.tool nvimdiff
   git config mergetool.prompt false
   git config difftool.prompt false
   git config mergetool.keepBackup false
   git config merge.conflictStyle zdiff3
   ```

2. Review what is coming in (close each nvim with `:qa`):

   ```bash
   git log --oneline --graph --all
   git diff --name-status master...feature-chocolate   # M dessert.txt, M ingredients.txt, M menu.txt, D specials.txt
   git difftool master...feature-chocolate
   ```

3. Start the merge and look at the conflicts:

   ```bash
   git merge feature-chocolate
   git status                                  # 3 x "both modified", 1 x "deleted by them"
   git diff --name-only --diff-filter=U
   ```

4. Resolve with nvimdiff:

   ```bash
   git mergetool
   ```

   - `dessert.txt`: `]c` to each conflict. Flavor: `:diffget LOCAL`, `:diffget REMOTE` or type e.g. `Flavor: Strawberry & Chocolate`. Sauce/Topping: `:diffget REMOTE`, then edit `Topping` by hand if you want `Chocolate Chips` (keep `Sauce: Fudge`!). Container: pick one. `:wqa`.
   - `menu.txt`: keep both mains (`Main: Steak` and `Main: Pizza`) and pick or keep both drinks. `:wqa`.
   - `ingredients.txt`: remove the marker lines and keep `Strawberries`, `Cream`, `Cocoa`, `Dark Chocolate`. `:wqa`.
   - `specials.txt`: answer `m` (keep) or `d` (delete) at the prompt.

5. Check and commit the merge:

   ```bash
   git status                         # "All conflicts fixed but you are still merging."
   grep -n '<<<<<<<\|>>>>>>>' *.txt   # no output expected
   git commit --no-edit
   git show --cc HEAD
   git log --oneline --graph --all    # master now has a merge commit with two parents
   ```

6. Rebase the old branch:

   ```bash
   git switch feature-vanilla
   git rebase master                  # stops at "Use real vanilla beans" (dessert.txt)
   git mergetool                      # :diffget REMOTE keeps "Flavor: Vanilla Bean" (your commit), :wqa
   git rebase --continue              # stops at "Serve coffee with dessert" (menu.txt)
   git mergetool                      # keep master's drink(s) AND add "Drink: Coffee", :wqa
   git rebase --continue              # "Successfully rebased and updated refs/heads/feature-vanilla."
   git log --oneline --graph --all
   ```

   `feature-vanilla` should now be two commits directly on top of the merge commit on `master`, with no merge commits of its own. If you choose `LOCAL` for the flavor, the first commit no longer changes anything. Recent Git versions then simply drop it on `--continue`, so the branch ends up with only one commit (older versions may ask you to run `git rebase --skip`).

7. Verify:

   ```bash
   cd ..
   ./verify.sh                        # "Well done! ..."
   ```

</details>

## Real-world use

- Use `git difftool A...B` to review a branch (or a pull request you fetched) before merging, and `git mergetool` whenever a merge, rebase, cherry-pick or `stash pop` stops with conflicts.
- Set `merge.conflictStyle zdiff3` globally. Seeing BASE makes conflicts much easier to judge, with or without a tool.
- Only rebase branches that nobody else has based work on. If you must update a rebased branch that is already pushed, use `git push --force-with-lease` instead of `--force`.
