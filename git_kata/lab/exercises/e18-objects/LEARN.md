# Learn: git objects

Everything git stores lives in `.git/objects` as **objects**, and each
object is named by the SHA-1 hash of its content. Once you know the four
object types and how they point to each other, the rest of git (branches,
merges, rebase, reflog) is easy to picture.

---

## 1. The four object types

| Type | Holds | Points to |
|------|-------|-----------|
| **blob** | the content of one file (no name, no permissions) | nothing |
| **tree** | a folder: names, modes and hashes of blobs and subtrees | blobs, trees |
| **commit** | one tree (the snapshot), parent commits, author, committer, message | a tree, parents |
| **tag** | an annotated tag: tagger, message, the object it tags | usually a commit |

```
commit 3f1e...  ──tree──▶  tree 3c36...
  │                         ├── README.md        → blob c0c5...
  │ parent                  ├── docs/            → tree 983e...
  ▼                         │     ├── copy-of-readme.md → blob c0c5... (same!)
commit 4c60...              │     └── guide.md   → blob 8c0d...
                            └── src/             → tree 1a23...
```

Branches and tags are not objects. They are small files (refs) that
contain a commit hash: `.git/refs/heads/main`.

## 2. Looking at objects

```bash
git cat-file -t HASH        # the type
git cat-file -p HASH        # the content, pretty-printed
git cat-file -s HASH        # the size
git rev-parse main:README.md     # hash of the blob for a path in a commit
git rev-parse main:src           # hash of a subtree
git rev-parse main^{tree}        # hash of the commit's top tree
git ls-tree main                 # the top tree
git ls-tree -r main              # every file, recursively
```

A commit:

```
$ git cat-file -p main
tree 3c365aabcc2d4e3dfc480589b0123d88a0beba4c
parent 4c6058f807b6cfe0a2ede4fd326f24af36b6ca6f
parent 82c48701f2f447be16ef64077ef8612698fd1c47
author Ada Lovelace <ada@example.com> 1709298000 +0000
committer Ada Lovelace <ada@example.com> 1709298000 +0000

Merge branch 'docs'
```

A merge commit has two `parent` lines; the first commit has none. The
timestamps are seconds since 1970 plus the time zone.

A tree:

```
$ git ls-tree main
100644 blob c0c538ae619b82474e086e9f6d49b3ba561d7194	README.md
040000 tree 983e8bfc22eccba8e237a3ebd2bd584ca5ccfa28	docs
040000 tree 1a2385ae4740ebee1dd888b0004a944b39c2d725	src
```

Mode `100644` is a normal file, `100755` executable, `120000` a symlink,
`040000` a folder (tree), `160000` a submodule (e21).

A blob is just the content:

```
$ git cat-file -p c0c538a
# Objects
Everything git stores is an object.
```

## 3. Content addressing

The hash is computed from the content (for a blob: `blob <size>\0`
followed by the bytes). Consequences:

- **Same content, same object.** Two files with identical content share
  one blob, in one commit or across thousands of commits:
  ```
  100644 blob c0c538ae...	README.md
  100644 blob c0c538ae...	docs/copy-of-readme.md
  ```
- **Snapshots, but cheap.** Each commit's tree lists every file, but an
  unchanged file points to the blob that is already there. Only changed
  files add new blobs. Git stores **snapshots**, not diffs; diffs are
  computed when you ask for them.
- **Nothing can change unnoticed.** Changing a byte in a blob changes its
  hash, which changes the tree that lists it, which changes the commit,
  which changes every later commit (their `parent` lines). That is why
  "editing" history always creates new commits.

```bash
echo 'hello kata' | git hash-object --stdin       # compute only
echo 'hello kata' | git hash-object -w --stdin    # compute and store
```

## 4. Building a commit by hand

The porcelain commands (`add`, `commit`) are built from plumbing:

| Porcelain | Plumbing behind it |
|-----------|--------------------|
| `git add FILE` | `git hash-object -w FILE` + `git update-index --add` |
| `git commit` | `git write-tree` + `git commit-tree` + `git update-ref` |

```bash
blob=$(echo 'hello kata' | git hash-object -w --stdin)
export GIT_INDEX_FILE=/tmp/idx          # a scratch index: the real one stays untouched
git read-tree main                      # index = main's tree
git update-index --add --cacheinfo "100644,$blob,hello.txt"
tree=$(git write-tree)                  # index -> tree object
commit=$(git commit-tree "$tree" -p main -m "Made by hand")
git update-ref refs/heads/handmade "$commit"   # point a branch at it
unset GIT_INDEX_FILE
```

The index (`.git/index`) is the staging area of e02: a list of paths
with blob hashes, from which `write-tree` builds the trees.

## 5. Inside `.git`

```
.git/HEAD           ref: refs/heads/main   (or a hash when detached)
.git/config         the local config (e00)
.git/refs/heads/    one file per branch
.git/refs/tags/     one file per tag
.git/refs/remotes/  remote-tracking branches (e15)
.git/packed-refs    many refs in one file (after git gc)
.git/objects/       the object database
.git/index          the staging area
.git/logs/          the reflog (e16)
.git/hooks/         hook scripts (e19)
.git/info/exclude   your private ignore rules (e04)
```

## 6. Loose objects and packs

New objects are stored one file each, compressed:
`.git/objects/c0/c538ae...` (the first two hex digits are the folder).
`git gc` packs them into `.git/objects/pack/*.pack`, where similar
objects are stored as deltas against each other: very compact, and
still logically snapshots. Git runs `gc` automatically now and then.

```
$ git count-objects -v
count: 0           ← loose objects
in-pack: 18        ← objects in packs
packs: 1
```

`git fsck` checks the whole database and lists dangling objects
(nothing points to them, e16).

---

## Cheat sheet

| Task | Command |
|------|---------|
| type / content of an object | `git cat-file -t X` / `git cat-file -p X` |
| hash of a file in a commit | `git rev-parse REV:PATH` |
| a commit's tree | `git rev-parse REV^{tree}`, `git ls-tree REV` |
| all files with blob hashes | `git ls-tree -r REV` |
| hash of content | `git hash-object [-w] FILE` |
| index → tree | `git write-tree` |
| tree → commit | `git commit-tree TREE -p PARENT -m MSG` |
| move a ref | `git update-ref refs/heads/NAME HASH` |
| where HEAD points | `cat .git/HEAD`, `git symbolic-ref HEAD` |
| pack objects | `git gc` |
| check the database | `git fsck` |
