# Git Kata: Git objects

Objects are stored in `<repository>/.git/objects` in subfolders matching the first two chars of the sha.
`fc1da6e8f` is therefore the file: `.git/objects/fc/1da6e8f`.

`git cat-file` inflates and shows the content of whatever _ref_ you pass it.
`-p` asks `cat-file` to pretty-print the content of an object.

`git ls-tree master .` inflates and lists the content of a folder.

## Setup:

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

## Task

1. Using `git ls-tree` and `git cat-file`, draw the entire Git data structure.
	- What tree and blob objects do you have and what do they point at?
	- What commits point inside this graph and where?

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

All commands are run inside `investigation/exercise` after `source setup.sh`. The setup creates four commits on `master`: "add test.md", "Add folders", "Put data in main.h" and "Fill test.md". Commit hashes depend on your name and the time, so yours will differ, but blob and tree hashes only depend on content and will match the ones below.

1. Find the commits:

   ```bash
   git log --oneline
   ```

   Four commits, newest ("Fill test.md") first.

2. Inspect the newest commit:

   ```bash
   git cat-file -t HEAD     # commit
   git cat-file -p HEAD
   ```

   You see `tree fed4d73...`, a `parent` line pointing to the "Put data in main.h" commit, the author/committer and the message.

3. Walk the root tree of that commit:

   ```bash
   git cat-file -p HEAD^{tree}     # same as: git ls-tree HEAD
   ```

   Two entries: `tree 68ebdec... src` and `blob 3e01ae0... test.md`.

4. Walk down into the subdirectories and read a blob:

   ```bash
   git ls-tree HEAD src/           # blob e69de29 src/file.c, tree 7f36089 src/main
   git ls-tree HEAD src/main/      # blob 49f2298 src/main/main.h
   git cat-file -p 49f2298         # This is more data
   git cat-file -p 3e01ae0         # This is also a bunch of data
   git cat-file -s e69de29         # 0 (the empty file)
   ```

5. See the whole snapshot of every commit at once:

   ```bash
   git ls-tree -r -t HEAD
   git ls-tree -r -t HEAD~1
   git ls-tree -r -t HEAD~2
   git ls-tree -r -t HEAD~3
   ```

   Compare the hashes between commits. Summary of what you should find:

   | Commit | Root tree | `src` | `src/main` | `test.md` | `src/file.c` | `src/main/main.h` |
   | --- | --- | --- | --- | --- | --- | --- |
   | add test.md | `e87cae3` | - | - | `e69de29` (empty) | - | - |
   | Add folders | `4512810` | `58fa9ab` | `e02e63f` | `e69de29` | `e69de29` | `e69de29` |
   | Put data in main.h | `1de0b93` | `68ebdec` | `7f36089` | `e69de29` | `e69de29` | `49f2298` |
   | Fill test.md | `fed4d73` | `68ebdec` (reused) | `7f36089` (reused) | `3e01ae0` | `e69de29` | `49f2298` |

6. Check the raw storage and the refs:

   ```bash
   ls .git/objects                 # 2-character folders (plus info/ and pack/)
   cat .git/HEAD                   # ref: refs/heads/master
   cat .git/refs/heads/master      # hash of the "Fill test.md" commit
   ```

   In total there are 15 objects: 4 commits, 8 trees and 3 blobs. Draw them as boxes: each commit points to its root tree and its parent commit, each tree points to its blobs/subtrees, and `master` (with `HEAD` on it) points to the newest commit.

</details>

