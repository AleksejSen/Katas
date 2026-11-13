# Disk full: the space that won't come back

**Scenario:** Last night someone saw `/var/log/app/debug.log` growing huge and
ran `rm` on it. But `df` still shows the space as used, and `du` can't find
it anywhere. On top of that, the session cache directory has exploded into
thousands of tiny files.

### Tasks

1. Compare what `df -h /` and `du -shx /` report. (Not checked: just see
   the difference.)

2. A process still has the **deleted** log file open, so its space can't be
   freed. Find that process and write its **PID** to `~/answers/07-pid.txt`.

3. What was the deleted file's **full original path**?
   → `~/answers/07-file.txt`

4. **Free the space without stopping the process.** It's the production
   log shipper and restarting it is not allowed right now. When you're done,
   the process must still run and the deleted file's size must be `0`.

5. How many **files** are in `/var/cache/app/sessions` (including
   subdirectories)? → `~/answers/07-sessions.txt`

6. Delete the session files **older than 2 days** (there are recent ones
   that must stay). Many files: use a method that doesn't break with
   *"Argument list too long"*.

Check with:

```bash
kata check 07
```
