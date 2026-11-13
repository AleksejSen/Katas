# Processes: find and tame the resource hogs

**Scenario:** Users report the server is slow. `uptime` shows a high load
average. Something is burning CPU and something is eating memory. A backup
job is also running and slowing everything down, but it **must finish**.

The scenario starts several processes in the background when you run
`kata start 05`.

### Tasks

1. Find the process using the **most CPU**. Write its **PID** to
   `~/answers/05-cpu-pid.txt`.

2. Find the process using the **most memory** (resident memory, RSS).
   Write its **PID** to `~/answers/05-mem-pid.txt`.

3. Which **user** runs these two processes? → `~/answers/05-user.txt`

4. **Stop the CPU hog.** It's a runaway report job. Try a normal (polite)
   kill first and see what happens. It must be gone in the end.

5. **Don't kill the backup job** (`backup-agent`). Make it run at the
   **lowest possible priority** (nice value `19`) so it only uses CPU nobody
   else needs. It must keep running.

6. **Stop the memory hog** by **name** instead of PID, with a normal
   SIGTERM. (It shuts down cleanly when asked.)

7. What was the **1-minute load average** right before you killed anything?
   Not checked; just learn where to read it.

Check with:

```bash
kata check 05
```

If you break things, run `kata start 05` again to restart all processes.
