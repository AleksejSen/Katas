# Learn: Git objects

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Everything is an object:** git stores data as *blobs* (file content), *trees* (directories: a list of names pointing to blobs and other trees) and *commits* (a pointer to one root tree, zero or more parent commits, author info and a message).
- **Content addressing:** the hash of an object is computed from its content. Identical content is stored once: all empty files in this kata (`test.md`, `src/file.c` and `src/main/main.h` in the early commits) share the same blob `e69de29`, the well-known hash of an empty file.
- **File names live in trees, not blobs:** a blob only contains bytes. The name `main.h` is an entry in the `src/main` tree, which is why identical files with different names share one blob.
- **Unchanged parts are reused:** a new commit only creates new objects for what changed. In the last commit ("Fill test.md") only `test.md` changed, so the new root tree reuses the existing `src` tree.
- **Refs are just pointers:** a branch like `master` is a file containing a commit hash, and `HEAD` normally points to a branch. Commits link backwards to their parents, forming the history graph.

## Commands

### `git log`

Lists the commits and their (short) hashes, which are your entry points into the object graph. `--format=raw` also prints the `tree` and `parent` hashes of every commit.

```bash
git log --oneline
git log --format=raw
```

### `git cat-file -t <object>`

Prints the **type** of an object: `commit`, `tree`, `blob` or `tag`.

```bash
git cat-file -t HEAD
git cat-file -t e69de29
```

### `git cat-file -p <object>`

**Pretty-prints** an object. For a commit: its tree, parent(s), author, committer and message. For a tree: the list of entries (mode, type, hash, name). For a blob: the raw file content.

```bash
git cat-file -p HEAD
git cat-file -p HEAD^{tree}
git cat-file -p 49f2298
```

### `git cat-file -s <object>`

Prints the size of the object content in bytes.

```bash
git cat-file -s 3e01ae0
```

### `git ls-tree <tree-ish> [path]`

Lists the entries of a tree object (one directory level). `<tree-ish>` can be a commit, branch, tag or tree hash. Note the trailing slash: `src/` lists the directory's contents, while `src` shows only the `src` entry itself.

```bash
git ls-tree master
git ls-tree master src/
git ls-tree HEAD~2
```

### `git ls-tree -r -t <tree-ish>`

`-r` recurses into subdirectories, `-t` also shows the tree objects themselves while recursing. Great for seeing the whole snapshot at once.

```bash
git ls-tree -r -t master
```

### `git rev-parse <rev>`

Turns any name (branch, `HEAD~1`, `commit:path`) into the full object hash.

```bash
git rev-parse HEAD
git rev-parse HEAD^{tree}
git rev-parse master:src/main
```

### `ls .git/objects`, `cat .git/HEAD`, `cat .git/refs/heads/master`

Plain shell commands to look at the raw storage: one subfolder per first two hash characters, and refs that are small text files containing a hash (or `ref: refs/heads/master` for `HEAD`). Object files are zlib-compressed, so use `git cat-file` rather than `cat` to read them.

Revision syntax you can pass to the commands above: `HEAD~1` (parent of HEAD), `HEAD~2` (grandparent), `<commit>^{tree}` (the root tree of a commit), `<commit>:<path>` (the blob or tree at that path in a commit).

## Real-world use

- Understanding the object model makes the rest of git easier to reason about: a branch is just a pointer, a commit is a snapshot (not a diff), and "lost" commits still exist as objects until garbage collection.
- `git cat-file -p <commit>` and `git show <commit>:<path>` are handy for reading a file as it was in an old commit without checking it out.
- Never edit files in `.git/objects` or `.git/refs` by hand in a real repository. Use git commands (`git update-ref`, `git branch`, etc.) instead.
