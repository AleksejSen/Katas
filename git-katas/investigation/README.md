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

## Commands explained

| Command | Variants used here | What it does |
| --- | --- | --- |
| `git log` | `git log --oneline`, `git log --format=raw` | Lists the commits and their (short) hashes, which are your entry points into the object graph. `--format=raw` also prints the `tree` and `parent` hashes of every commit. |
| `git cat-file -t <object>` | `git cat-file -t HEAD`, `git cat-file -t e69de29` | Prints the **type** of an object: `commit`, `tree`, `blob` or `tag`. |
| `git cat-file -p <object>` | `git cat-file -p HEAD`, `git cat-file -p HEAD^{tree}`, `git cat-file -p 49f2298` | **Pretty-prints** an object. For a commit: its tree, parent(s), author, committer and message. For a tree: the list of entries (mode, type, hash, name). For a blob: the raw file content. |
| `git cat-file -s <object>` | `git cat-file -s 3e01ae0` | Prints the size of the object content in bytes. |
| `git ls-tree <tree-ish> [path]` | `git ls-tree master`, `git ls-tree master src/`, `git ls-tree HEAD~2` | Lists the entries of a tree object (one directory level). `<tree-ish>` can be a commit, branch, tag or tree hash. Note the trailing slash: `src/` lists the directory's contents, while `src` shows only the `src` entry itself. |
| `git ls-tree -r -t <tree-ish>` | `git ls-tree -r -t master` | `-r` recurses into subdirectories, `-t` also shows the tree objects themselves while recursing. Great for seeing the whole snapshot at once. |
| `git rev-parse <rev>` | `git rev-parse HEAD`, `git rev-parse HEAD^{tree}`, `git rev-parse master:src/main` | Turns any name (branch, `HEAD~1`, `commit:path`) into the full object hash. |
| `ls .git/objects`, `cat .git/HEAD`, `cat .git/refs/heads/master` | | Plain shell commands to look at the raw storage: one subfolder per first two hash characters, and refs that are small text files containing a hash (or `ref: refs/heads/master` for `HEAD`). Object files are zlib-compressed, so use `git cat-file` rather than `cat` to read them. |

Revision syntax you can pass to the commands above: `HEAD~1` (parent of HEAD), `HEAD~2` (grandparent), `<commit>^{tree}` (the root tree of a commit), `<commit>:<path>` (the blob or tree at that path in a commit).

## Concepts

- **Everything is an object:** git stores data as *blobs* (file content), *trees* (directories: a list of names pointing to blobs and other trees) and *commits* (a pointer to one root tree, zero or more parent commits, author info and a message).
- **Content addressing:** the hash of an object is computed from its content. Identical content is stored once: all empty files in this kata (`test.md`, `src/file.c` and `src/main/main.h` in the early commits) share the same blob `e69de29`, the well-known hash of an empty file.
- **File names live in trees, not blobs:** a blob only contains bytes. The name `main.h` is an entry in the `src/main` tree, which is why identical files with different names share one blob.
- **Unchanged parts are reused:** a new commit only creates new objects for what changed. In the last commit ("Fill test.md") only `test.md` changed, so the new root tree reuses the existing `src` tree.
- **Refs are just pointers:** a branch like `master` is a file containing a commit hash, and `HEAD` normally points to a branch. Commits link backwards to their parents, forming the history graph.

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

## Real-world use

- Understanding the object model makes the rest of git easier to reason about: a branch is just a pointer, a commit is a snapshot (not a diff), and "lost" commits still exist as objects until garbage collection.
- `git cat-file -p <commit>` and `git show <commit>:<path>` are handy for reading a file as it was in an old commit without checking it out.
- Never edit files in `.git/objects` or `.git/refs` by hand in a real repository. Use git commands (`git update-ref`, `git branch`, etc.) instead.
