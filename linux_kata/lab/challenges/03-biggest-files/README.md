# Disk space: find what's eating the disk

**Scenario:** Monitoring alerts: *"/srv/data is at 92%"*. Your manager asks
what is using the space and wants the junk cleaned up before it hits 100%.

All work happens under `/srv/data`. Some file names contain spaces and some
files are hidden (start with `.`). Your commands must handle both.

### Tasks

1. Write the **full paths of the 5 largest files** under `/srv/data`
   (searching all subdirectories), **largest first**, one per line, to
   `~/answers/03-top5.txt`.

2. Which **direct subdirectory** of `/srv/data` uses the most disk space?
   Write its full path (e.g. `/srv/data/something`) to
   `~/answers/03-bigdir.txt`.

3. How many files under `/srv/data` are **larger than 10 MB**? Write the number
   to `~/answers/03-count.txt`.

4. What is the **total size of all `.log` files** under `/srv/data`, in
   **whole megabytes** (MiB, rounded down)? Write the number to
   `~/answers/03-logs-mb.txt`.

5. **Clean up:** delete every `*.tmp` file under `/srv/data` that is **older
   than 7 days**. Keep the newer `.tmp` files (a job is still using them).

6. **Clean up:** delete all **empty directories** under `/srv/data/cache`.

Check with:

```bash
kata check 03
```
