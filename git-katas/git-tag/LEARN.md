# Learn: Tagging of the commits

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **A tag is a ref** stored under `refs/tags/`, like a branch, but it does not move when you commit. It permanently names one commit.
- **Lightweight vs. annotated**: a lightweight tag is only a pointer; an annotated tag is its own object containing who tagged, when, and a message (and can be GPG-signed). Use annotated tags for releases.
- **Tags point to commits, not branches**: you can tag any commit in history by hash or relative name (`HEAD~1`).
- **Deleting a tag never deletes commits**; it only removes the name.
- **Tags are shared explicitly**: you must push them, and fetching may pick them up from the remote.

## Commands

### `git tag`

Lists tags. `git tag -l "dummy*"` filters with a glob; `git tag -n` also prints the annotation message (or the commit subject for lightweight tags).

Variants: `-l` / `--list "<pattern>"`, `-n`

### `git tag <name> [<commit>]`

Creates a **lightweight** tag: just a name pointing to a commit (HEAD if no commit is given).

```bash
git tag v0.1 HEAD~1
```

### `git tag -a <name> -m "<msg>" [<commit>]`

Creates an **annotated** tag: a separate tag object with tagger, date and message.

Variants: `-a`, `-m`, `-s` (signed)

```bash
git tag -a v1.0 -m "Release 1.0"
```

### `git tag -d <name>`

Deletes a tag locally. It does not touch commits.

```bash
git tag -d dummy
```

### `git show <tag>`

For an annotated tag shows tagger, date and message, then the commit. For a lightweight tag shows only the commit.

```bash
git show dummy2
```

### `git rev-parse <tag>`

Prints the hash a name resolves to. For an annotated tag this is the tag object's hash; `git rev-parse dummy2^{commit}` gives the commit it points to.

Variants: `<tag>^{commit}`

### `git cat-file -t <tag>`

Prints the object type: `commit` for a lightweight tag, `tag` for an annotated one.

### `git push <remote> <tag>` / `git push --tags`

Tags are not pushed by default. Push one tag with `git push origin v1.0`, all with `git push origin --tags`, delete a remote tag with `git push origin --delete v1.0`.

```bash
git push origin --delete <tag>
```

### `git log --oneline --decorate`

Shows commits with their tags and branches next to them.

## Real-world use

- Tag every release with an annotated tag (`git tag -a v2.3.1 -m "Release 2.3.1"`) and push it (`git push origin v2.3.1`); CI pipelines often build/deploy on new tags.
- Use `git describe` to get a version string like `v2.3.1-4-gabc123` based on the nearest tag.
- Safety tip: don't move or re-create a tag that was already pushed; others may already have the old one. Make a new version tag instead.
