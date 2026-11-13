# Backups: tar, compression and rsync

**Scenario:** The website at `/srv/website` has no backups. A new release
arrived as a tarball. And one config file needs restoring from it.

Look around first: `tree -a /srv/website` (or `find /srv/website`).

### Tasks

1. **Backup archive.** Create `/backup/website.tar.gz`, a gzip-compressed
   tar of `/srv/website` that **excludes**:
   - all `*.log` files
   - the `cache` directory (and everything in it)

   Inside the archive, paths must start with `website/` (e.g.
   `website/index.html`), not with `/srv/...`.

2. **Inspect without extracting.** How many **regular files** (not
   directories) are inside `/srv/incoming/release-2.4.1.tar.gz`?
   → `~/answers/09-count.txt`

3. **Read one file from the archive without extracting it.** What is the
   value of `version=` in `config/app.conf` inside the release tarball?
   → `~/answers/09-version.txt` (just the value, e.g. `1.2.3`)

4. **Partial restore.** Extract **only** `config/app.conf` from the release
   tarball into `/tmp/restore/`. Nothing else may be extracted.

5. **Mirror.** Sync `/srv/website` into `/backup/mirror/` with `rsync` so the
   mirror is an **exact copy**: same files, and files that no longer exist
   in the source are removed from the mirror. (The mirror is out of date
   and contains a stale `old-page.html`.)

6. **Compress a big log.** Compress `/srv/website/logs/access.log` with
   `gzip` so that only `access.log.gz` remains. Then, without decompressing
   it to disk, count how many lines contain `POST`.
   → `~/answers/09-posts.txt`

Check with:

```bash
kata check 09
```
