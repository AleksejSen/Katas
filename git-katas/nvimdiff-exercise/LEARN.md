# Learn: nvimdiff Merge Conflict Resolution

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Three-way merge and BASE**: Git compares both sides with their common ancestor (`git merge-base`). A change made on only one side is taken automatically; only lines changed differently on both sides become conflicts. That is why `Portion: Large` and `Price: 4 EUR` merge silently.
- **Conflict state lives in the index**: An unmerged file has up to three entries in the index (base, ours, theirs; see `git ls-files -u`). Resolving means replacing them with one normal entry, which is what `git add`/`git rm` (or mergetool) do.
- **Merge vs. rebase**: A merge resolves everything once and records a merge commit with two parents. A rebase rewrites your branch as new commits on top of the target, so you may resolve conflicts once per commit, and the result is a linear history.
- **ours/theirs swap during rebase**: During a rebase `HEAD`/`LOCAL`/`--ours` is the branch you rebase *onto* and `REMOTE`/`--theirs` is *your* commit being replayed.
- **Modify/delete conflicts**: When one side edits a file and the other deletes it there are no markers; you resolve by choosing to keep (`git add`) or delete (`git rm`) the file.

## Commands

The task in [README.md](README.md) explains the commands in detail. This is a short summary of what each one does to your repository.

### `git config <key> <value>`

Writes a setting to `.git/config` (this repo) or `~/.gitconfig` with `--global`. Changes nothing in history or files.

```bash
git config merge.tool nvimdiff
```

### `git difftool A...B [-- path]`

Same as `git diff`, but opens each file pair in a tool. Read only: no changes to working directory, index or history.

```bash
git difftool master...feature-chocolate -- menu.txt
```

### `git diff --name-status A...B`

Lists changed files with a letter: `M` modified, `A` added, `D` deleted. Read only.

### `git merge <branch>`

Creates a merge commit joining `<branch>` into the current branch. On conflicts it stops **before** committing: clean changes are staged, conflicted files are left with markers in the working directory and as "unmerged" entries (stages 1/2/3 = base/ours/theirs) in the index. `MERGE_HEAD` records what is being merged.

### `git mergetool [file]`

Opens each unmerged file in the configured tool. After you save and quit successfully, it runs `git add` on the file (marks it resolved).

### `git status`

Shows `both modified`, `deleted by them` etc. during a merge or rebase, and which step of a rebase you are in.

### `git diff --name-only --diff-filter=U`

Lists only unmerged (conflicted) paths.

### `git log --merge`

During a conflict, shows only commits from either side that touched the conflicted files.

### `git checkout -m / --ours / --theirs <file>`

Recreates the conflict markers in a file, or replaces the file completely with one side. Newer equivalent: `git restore --merge` / `--ours` / `--theirs <file>`. Overwrites the working-directory file.

### `git add` / `git rm`

Marks a conflicted file as resolved (keep it / delete it). Used for `specials.txt`.

### `git commit`

Finishes the merge. The new commit has two parents (`HEAD` and `MERGE_HEAD`).

### `git merge --abort`

Throws away the merge in progress and restores the state before `git merge`.

### `git reset --hard ORIG_HEAD`

Moves the branch back to before the last merge/rebase and resets index and working directory. Destroys uncommitted work.

### `git switch <branch>`

Moves `HEAD` to another branch (older form: `git checkout <branch>`).

### `git rebase master`

Replays the current branch's commits one by one on top of `master`, creating **new** commits. Stops at each conflicting commit.

### `git rebase --continue / --skip / --abort`

Commit the resolved step and go on / drop this commit / return to the original branch state.

### `git show --cc HEAD`

Shows a merge commit as a *combined diff*: only lines that differ from both parents, i.e. how the conflicts were resolved.

### `git log --oneline --graph --all`

Draws the commit graph of all branches.

## Real-world use

- Use `git difftool A...B` to review a branch (or a pull request you fetched) before merging, and `git mergetool` whenever a merge, rebase, cherry-pick or `stash pop` stops with conflicts.
- Set `merge.conflictStyle zdiff3` globally. Seeing BASE makes conflicts much easier to judge, with or without a tool.
- Only rebase branches that nobody else has based work on. If you must update a rebased branch that is already pushed, use `git push --force-with-lease` instead of `--force`.
