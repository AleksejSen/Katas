# Backups: write backup.sh with retention and a lock

**Scenario:** the site in `~/practice/02/site/` is backed up by hand, when
someone remembers. Write `~/practice/02/backup.sh` so cron can run it every
night: timestamped archives, junk left out, old archives pruned, and never
two runs at the same time.

Look around first: `find ~/practice/02/site`.

### What backup.sh must do

Usage: `backup.sh [-n KEEP] SRC DEST`

1. Create `DEST` if it does not exist.
2. Create `DEST/NAME-STAMP.tar.gz`, where NAME is the **last part** of
   `SRC` (`site`) and STAMP is `date +%Y%m%d-%H%M%S`. If the environment
   variable `BACKUP_STAMP` is set, use it as STAMP instead (the checker
   uses this to simulate different nights).
3. Paths inside the archive start with `NAME/` (`site/index.html`), not
   with the full path.
4. Leave out every `*.tmp` file and every directory called `cache`.
5. After a successful backup, keep only the **KEEP newest** archives of
   that NAME in DEST (default **5**) and delete the rest. Archives of other
   names in DEST are never touched. (STAMP sorts by time, so "newest" =
   last in name order.)
6. Print the path of the new archive and then `kept N, removed M`.
7. **Lock:** while running, hold the lock directory `DEST/.backup.lock`.
   If it already exists, print `error: another backup is running` to
   stderr and exit **1** without doing anything. The lock must be removed
   when the script ends, also after an error (use a trap).

Errors:

- SRC is not a directory: `error: SRC is not a directory` on stderr, exit 1.
- wrong number of arguments or a bad `-n`: a line starting with `usage:`
  on stderr, exit 2.

Check with:

```bash
kata check 2
```
