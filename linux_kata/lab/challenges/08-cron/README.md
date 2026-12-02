# Cron: schedule jobs and hunt for persistence

**Scenario:** Two tasks today. First, set up the scheduled jobs the team asked
for. Second, after the backdoor from challenge 06, security thinks the
attacker left **scheduled jobs** behind to get back in. Find and remove them
without breaking the legitimate jobs.

### Part A: schedule jobs

1. Make sure the **cron daemon is running**, and that it starts at boot
   (the service is called `cron`).

2. As **your own user** (`student`), schedule `/opt/scripts/backup.sh` to run
   **every day at 02:30**.

3. As your own user, schedule `/opt/scripts/report.sh` to run **at 08:00 on
   weekdays only** (Monday to Friday).

4. Create a **system** cron file `/etc/cron.d/healthcheck` that runs
   `/opt/scripts/healthcheck.sh` **as root every 5 minutes**, appending
   both its output and errors to `/var/log/healthcheck.log`.

### Part B: remove the attacker's persistence

5. The user `appsvc` has a crontab. One entry downloads and runs a script
   from the internet. **Remove only that line.** The legitimate cleanup job
   in the same crontab must stay.

6. The attacker also dropped a file into a **system** cron directory.
   Find it and delete it. Write the full path of the file you deleted to
   `~/answers/08-cron-file.txt`.

7. What IP address does the attacker's job download from?
   → `~/answers/08-attacker-ip.txt`

Check with:

```bash
kata check 08
```
