# Learn: Introduction to LFS

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Pointer files**: With LFS, the Git repository only stores a tiny text file (version, `oid sha256:...`, `size`) for each large file. The real bytes live in the LFS store (`.git/lfs/objects` locally, `lfs/` on the remote/server).
- **Clean and smudge filters**: `.gitattributes` tells Git to pass matching files through the `lfs` filter. *Clean* runs on `git add` (real file -> pointer) and *smudge* runs on checkout (pointer -> real file). That is why your working directory always shows the real file.
- **`.gitattributes` must be committed**: The tracking rules are shared through the repository. If a teammate does not have the `.gitattributes` change, their `git add` would store the file as a normal blob.
- **LFS only affects new additions**: `file1.mp3` was committed before tracking existed, so it is still a normal Git blob in history. Tracking a pattern never rewrites old commits (that is what `git lfs migrate` is for).
- **Why it matters**: Every clone downloads the full history. Large binary files that change often make the repository huge. With LFS, clones only download the large file versions they actually check out.

## Commands

### `git lfs install`

Registers the LFS *clean/smudge filter* in your Git config and installs LFS hooks (e.g. `pre-push`) in the current repository. Without it, Git does not know how to turn pointer files into real content.

```bash
git lfs install           # once per user
git lfs install --local
```

### `git lfs track`

Adds a pattern to `.gitattributes` (e.g. `*.mpeg filter=lfs diff=lfs merge=lfs -text`). It does not stage or commit anything by itself; it only changes how *future* `git add` of matching files behaves. Without arguments it lists tracked patterns.

```bash
git lfs track '*.mpeg'
git lfs track            # no args
```

### `git lfs untrack`

Removes a pattern from `.gitattributes`. Files already committed stay in LFS.

```bash
git lfs untrack '*.mpeg'
```

### `git lfs status`

Like `git status`, but shows for each LFS-relevant file whether it will be stored as an LFS object or as a normal Git blob, and which LFS objects are waiting to be pushed.

```bash
git lfs status
```

### `git lfs ls-files`

Lists files in the current commit that are stored in LFS (`-s` adds sizes).

```bash
git lfs ls-files
git lfs ls-files -s
```

### `git status` / `git add` / `git commit` / `git push`

Normal commands. With LFS active, `git add` runs the *clean* filter: the big file goes into `.git/lfs/objects` and only a small pointer is put in the staging area. `git push` uploads the LFS objects (via the pre-push hook) before pushing the commits.

```bash
git add file2.mpeg
```

### `git cat-file`

Plumbing command that prints a Git object. `-p` pretty-prints its content and `-s` prints its size. `HEAD:path` means "the blob at `path` in the commit `HEAD`", so you see what Git *really* stored: the pointer, not the video.

```bash
git cat-file -p HEAD:file2.mpeg
git cat-file -s HEAD:file2.mpeg
```

### `git log`

Shows history. `--stat` shows that the commit touched `file2.mpeg`, even though only a pointer was stored.

```bash
git log --oneline --stat
```

### `git clone --no-local`

When cloning a local path Git normally hard-links/copies the object folder directly. `--no-local` forces the normal transport, so the clone behaves like one from a server, including downloading LFS content on checkout (*smudge* filter).

```bash
git clone --no-local remote newclone
```

### `git lfs pull` / `git lfs fetch`

Downloads LFS objects for the current checkout and replaces pointer files with real content. Useful if you cloned with `GIT_LFS_SKIP_SMUDGE=1` or LFS was not installed at clone time.

```bash
git lfs pull
```

### `git lfs migrate`

Rewrites **existing history** so that already committed files (like `file1.mp3` in this kata) are moved into LFS. This changes commit ids, so treat it like any history rewrite.

```bash
git lfs migrate import --include='*.mp3'
```

## Real-world use

- Use LFS for large binary assets that change over time (videos, images, audio, design files, game assets, datasets). Set up `git lfs track` **before** the first commit of such files, and commit `.gitattributes` early.
- Your Git host must support LFS (GitHub, GitLab, Bitbucket and Azure DevOps do) and it often has storage/bandwidth quotas.
- `git lfs migrate import` rewrites history. Only use it on unpushed history, or coordinate with the team and push with `git push --force-with-lease`.
