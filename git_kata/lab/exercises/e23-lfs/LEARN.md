# Learn: Git LFS

Git keeps every version of every file forever, and every clone gets all
of them. For source code that's fine; for videos, images, models and
archives it makes repositories huge and slow. **Git LFS** (Large File
Storage, a git extension) stores such files on a separate LFS server and
puts only a small text **pointer** into git. The real content is
downloaded when you check a version out.

---

## 1. Setting up

```bash
git lfs install            # once per user: adds the LFS filter to ~/.gitconfig
```

```ini
[filter "lfs"]
	clean = git-lfs clean -- %f
	smudge = git-lfs smudge -- %f
	process = git-lfs filter-process
	required = true
```

These are attribute **filters** (e20): when a file is added, the
*clean* filter stores the content in LFS and gives git a pointer; on
checkout, the *smudge* filter replaces the pointer with the content.

## 2. Tracking files

```bash
git lfs track "*.psd"           # writes the rule into .gitattributes
git lfs track "assets/**"
git lfs track                   # list the patterns
git add .gitattributes          # commit the rules, so everybody uses LFS for them
```

```
*.psd filter=lfs diff=lfs merge=lfs -text
```

Then add and commit the files as usual. Git only sees the pointer:

```
$ git cat-file -p HEAD:design.psd
version https://git-lfs.github.com/spec/v1
oid sha256:9fb73ca0e6913fb0269a3a1388490bc01c0b24cf2fe2eb830ef415049d871307
size 400000
```

```bash
git lfs ls-files                # files managed by LFS in the current commit
git lfs status                  # like git status, for LFS files
```

Track the pattern **before** adding the files. A file added before the
rule existed is stored in git normally, and stays so in old commits.

## 3. Push, clone, pull

```bash
git push                        # uploads the LFS files first, then the commits
git clone URL                   # downloads the LFS files of the checked-out commit
GIT_LFS_SKIP_SMUDGE=1 git clone URL    # only pointers (fast); later: git lfs pull
git lfs pull                    # download LFS files for the current checkout
git lfs fetch --all             # download every version (e.g. for a backup)
```

Hosting sites (GitHub, GitLab, Bitbucket) include an LFS server, with
storage quotas. In this lab the "server" is a bare repository on disk;
git-lfs then stores the files in its `lfs/objects/` folder.

If someone without git-lfs clones the repository, they get the pointer
files instead of the content. Everybody on the project needs
`git lfs install`.

## 4. Moving existing history to LFS

A big file already committed stays in every old commit, so the
repository stays big. `git lfs migrate` rewrites history (all commits
get new hashes, e06):

```bash
git lfs migrate info --everything                  # which file types take the most space
git lfs migrate import --include="*.bin" --everything   # rewrite all branches
git lfs migrate import --include="*.bin" --no-rewrite   # convert only from now on, no rewrite
```

`--everything` rewrites all local branches and tags. It needs a clean
working directory. Since the hashes change, everybody must re-clone (or
reset to the new history), and pushing needs `--force` on branches that
were already pushed. Coordinate with the team first.

## 5. Locking

Binary files can't be merged. LFS can lock them so two people don't
edit the same file at the same time:

```gitattributes
*.psd filter=lfs diff=lfs merge=lfs -text lockable
```

```bash
git lfs lock design.psd
git lfs locks
git lfs unlock design.psd
```

(Locking needs a server that supports it; a local folder doesn't.)

## 6. When to use LFS

- Large binaries that change: images, audio, video, design files, datasets,
  compiled artifacts you must keep in the repository.
- Not for source code or text: they diff and compress well in git.
- Very large or rarely needed data may belong outside git entirely
  (an artifact store, object storage).

---

## Cheat sheet

| Task | Command |
|------|---------|
| set up for your user | `git lfs install` |
| store a pattern in LFS | `git lfs track "*.psd"` + commit `.gitattributes` |
| what is in LFS | `git lfs ls-files` |
| the pointer git stores | `git cat-file -p HEAD:FILE` |
| download content | `git lfs pull` |
| clone without content | `GIT_LFS_SKIP_SMUDGE=1 git clone URL` |
| find big file types | `git lfs migrate info --everything` |
| move history to LFS | `git lfs migrate import --include="*.bin" --everything` |
| lock a file | `git lfs lock FILE` |
