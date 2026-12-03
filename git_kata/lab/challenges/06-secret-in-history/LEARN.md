# Learn: removing data from history

## First: the secret is compromised

Anyone who cloned or fetched the repository has the key, and so may
caches, CI logs and forks. Rewriting history doesn't change that.
**Rotate (revoke and replace) the secret first.** Removing it from
history is cleanup, not a fix.

## Finding it

```bash
git log --all -S sk_live_ --oneline       # commits that added/removed the text (e03)
git log --all --oneline -- .env           # commits that touched a file
git grep sk_live_ $(git rev-list --all)   # every commit that contains it
```

## Rewriting with git filter-repo

`git filter-repo` (a separate tool, the recommended replacement for the
old `git filter-branch`) rewrites every commit of every branch and tag:

```bash
git filter-repo --invert-paths --path .env            # remove a file everywhere
git filter-repo --path-glob '*.pem' --invert-paths    # remove by pattern
git filter-repo --replace-text replacements.txt       # replace text everywhere
git filter-repo --strip-blobs-bigger-than 10M         # drop huge files
git filter-repo --mailmap my.mailmap                  # fix author names (e06)
```

`replacements.txt`:

```
sk_live_51HxYzQ8vT2kLmN4pR7sW9==>***REMOVED***
regex:sk_live_[A-Za-z0-9]+==>***REMOVED***
```

Safety features to know:

- it refuses to run on a repository that isn't a fresh clone (`--force`
  overrides);
- it removes the `origin` remote afterwards, so you look before you push;
- it expires the reflog and repacks, so the old objects are really gone
  locally.

## After the rewrite

Every commit from the first changed one onwards has a new hash.

```bash
git remote add origin URL
git push --force origin --all
git push --force origin --tags
```

Then:

- everybody re-clones (old clones would push the secret back);
- on hosting sites, old commits may still be reachable through pull
  requests or caches; their support can purge them;
- add the file to `.gitignore`, and consider a pre-commit hook or secret
  scanner (e19) so it doesn't happen again.

## Smaller tools

- One unpushed commit: just amend or rebase (e06, e11).
- `git rm --cached FILE` only stops tracking from now on (e04); the old
  commits keep the file.
- BFG Repo-Cleaner is an older alternative to filter-repo for the same
  job.
