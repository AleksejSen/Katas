# Log rotation: write rotate.sh

**Scenario:** an old app on this box writes logs to `~/practice/01/logs/`
and they grow forever. There is no logrotate for it. Write
`~/practice/01/rotate.sh`, a small rotation tool, and make it robust: the
checker runs it many times, on fresh and on already-rotated directories.

Look around first: `ls -la ~/practice/01/logs`.

### What rotate.sh must do

Usage: `rotate.sh [-k KEEP] DIR`

For **each `*.log` file** directly in `DIR` (not in subdirectories):

1. If the log is **empty**, skip it and print `skipped NAME`.
2. Otherwise rotate it, oldest first:
   - delete `NAME.KEEP.gz` if it exists (the oldest one falls off)
   - rename `NAME.N.gz` to `NAME.(N+1).gz` for N = KEEP-1 down to 2
   - **gzip** `NAME.1` to `NAME.2.gz`
   - rename `NAME` to `NAME.1`
   - create a new **empty** `NAME` with the **same permissions** as the
     old one
   - print `rotated NAME`
3. `KEEP` (default **3**) is the highest number that may exist. With
   `-k 3`, after many runs you have `app.log`, `app.log.1`, `app.log.2.gz`,
   `app.log.3.gz` and nothing older.

Errors:

- `DIR` missing or not a directory: print `error: DIR is not a directory`
  to **stderr** and exit **1**.
- no `DIR` argument, or a `-k` value that is not a positive integer >= 2:
  print a line starting with `usage:` to **stderr** and exit **2**.
- a directory with no `*.log` files is fine: print nothing, exit 0.

File names may contain **spaces** (`old app.log` is in the directory on
purpose). Print the names without the directory.

Check with:

```bash
kata check 1
```
