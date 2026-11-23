# Learn: Basic Cherry Pick

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Cherry-picking copies a change, not a commit.** Git works out the diff that a commit introduced compared with its parent and applies that diff to your current branch, making a brand-new commit with a new hash. The original commit on `feature` stays where it is.
- **Commit hashes depend on their parent.** The cherry-picked F on `master` has a different hash from F on `feature`, even though the change and message are the same, because its parent is different (D instead of E).
- **Range notation `A..B`** means "everything reachable from B that is not reachable from A". The left side is therefore *excluded*, which is why `F^..G` (F's parent up to G) is needed to include F.
- **`HEAD^` / `HEAD~1`** means "the parent of the commit HEAD points to". It is a handy relative reference that saves you copying hashes.
- **`reset --hard` moves the branch pointer.** It is a quick way to undo local commits that you have not shared yet, but it also throws away uncommitted work, so use it carefully.

## Commands

### `git log`

Shows commit history. `--oneline` prints one short line per commit, `--graph` draws the branch lines, `--all` includes every branch, not just the one you are on.

Variants: `--oneline`, `--graph`, `--all`

```bash
git log --oneline --graph --all
```

### `git cherry-pick <commit>`

Takes the changes introduced by one commit and replays them as a **new** commit on top of your current branch (`HEAD`). The new commit has the same message and content change but a new hash, because it has a different parent.

```bash
git cherry-pick <hash>
git cherry-pick 1a2b3c4
```

### `git cherry-pick <from>^..<to>`

Cherry-picks a range of commits, oldest first. `A..B` means "commits reachable from B but not from A", so A itself is excluded. Writing `A^..B` starts from A's parent so A is included.

Variants: `A..B`, `A^..B`

```bash
git cherry-pick 1a2b3c4^..5d6e7f8
```

### `git cherry-pick --continue` / `--abort`

If a cherry-pick hits a conflict, fix the files, `git add` them and run `--continue`, or run `--abort` to go back to how things were before.

### `git reset --hard <ref>`

Moves the current branch to `<ref>` and makes the staging area and working directory match it exactly. Commits after `<ref>` are no longer on the branch, and uncommitted changes are thrown away.

Variants: `HEAD^`, `HEAD~1`, `<hash>`

```bash
git reset --hard HEAD^
```

### `cat <file>`

Not a git command. It prints a file's contents so you can see what a commit changed.

```bash
cat names.txt
```

## Real-world use

- Backporting a bug fix: a fix was committed on a development branch and you need just that commit on a release or `main` branch, without merging everything else.
- Rescuing a single good commit from an abandoned or experimental branch.
- Safety tip: cherry-picking creates duplicate changes with different hashes. If the source branch is merged later, git usually handles this fine, but conflicts can appear. Prefer merging when you need *all* of a branch's changes. Only `reset --hard` away commits you have not pushed yet.
