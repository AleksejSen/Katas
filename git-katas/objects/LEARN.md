# Learn: Git objects

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Git is a content-addressable object database.** Everything is stored as an object, and its name (sha) is a hash of its content. Same content means same sha, so identical files are stored only once.
- **Four object types.** A **blob** stores file content (no file name). A **tree** stores a folder: a list of mode, type, sha and name for each entry. A **commit** points to one root tree, zero or more parent commits, and has author, committer and message. An annotated **tag** points to another object with a message.
- **Loose objects are zlib-compressed.** The file in `.git/objects/` is not readable with `cat`; it is zlib-compressed `"<type> <size>\0<content>"`. `git cat-file` decompresses ("inflates") it for you. Git later packs objects into `.git/objects/pack/*.pack`, so in older or cloned repositories a sha may not exist as a loose file.
- **History is a chain of commits.** Each commit has its parent's sha inside it. Because the sha covers the content, changing an old commit changes its sha and the sha of all commits after it. This is why rewriting history creates new commits.
- **Branches and `HEAD` are just pointers.** `master` is a file (`.git/refs/heads/master`) containing a commit sha. Commands that take a commit also accept branch names, tags, `HEAD` and expressions like `HEAD~2`.

## Commands

### `git log`

Lists commits with their sha. `git rev-parse HEAD` prints the full sha of the current commit.

Variants: `--oneline`, `--format=%H` (full sha)

### `ls .git/objects` / `find .git/objects -type f`

Shows the object database on disk. Each loose object is a file `.git/objects/<first 2 chars>/<other 38 chars>`. Objects can also be stored compressed together in `.git/objects/pack/`.

Variants: –

### `git cat-file -t <object>`

Prints the **type** of an object: `commit`, `tree`, `blob` or `tag`.

Variants: –

### `git cat-file -s <object>`

Prints the **size** of the object content in bytes.

Variants: –

### `git cat-file -p <object>`

**Pretty-prints** the content: a commit shows `tree`, `parent`, `author`, `committer` and the message; a tree shows its entries; a blob shows the file content.

Variants: –

```bash
git cat-file -p HEAD
```

### `git rev-parse <rev>`

Turns any name (branch, tag, `HEAD~2`, short sha) into the full sha. `HEAD^{tree}` is the tree of the current commit, `HEAD^` / `HEAD~1` is its first parent.

Variants: `HEAD^{tree}`, `HEAD~1`, `HEAD^`

### `git ls-tree <tree-ish> [<path>]`

Lists the entries of a tree. You can give it a commit or branch, and git uses that commit's tree.

Variants: `-r` (recurse into sub-folders), `--name-only`

```bash
git ls-tree master .
git ls-tree -r HEAD
```

## Real-world use

- `git cat-file -p` and `git ls-tree` help when you debug strange repository states, look at a file in another commit without checking it out, or check which commit a tag really points to (e.g. `git cat-file -p v1.0`).
- Knowing that commits are immutable and identified by content explains why rebase/amend create new commits, and why `git reflog` can still find "lost" commits: the objects are still there until garbage collection.
- Safety: never edit or delete files in `.git/objects` by hand. Use git commands; `git fsck` checks the database for problems.
