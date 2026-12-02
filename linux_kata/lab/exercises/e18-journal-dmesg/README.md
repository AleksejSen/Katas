# Logs: journalctl and dmesg

**Scenario:** two incidents. The billing job died overnight and the
backup tool reported a failure: dig through the **journal** to find out
what happened. And a database server crashed: its **kernel log** was saved
for you. Read it like a pro and find the hardware fault and the process
the kernel killed.

Practice files: `~/practice/e18/` · Answers: `~/answers/e18/`

The system journal is readable only by root and the groups `adm` and
`systemd-journal`: use `sudo journalctl`.

---

## The journal

1. How many messages with priority **err or worse** did the unit
   `kata-billing` log? → `q1`.
2. Which **invoice numbers** had a gateway timeout? Unique, sorted, one per
   line → `q2`.
3. With which **exit status** did the billing job's main process end? Just
   the number → `q3`.
4. The backup tool logs with the tag (identifier) `kata-backup`. Save its
   **last two** messages, **message text only** (no date, host or tag) → `q4`.
5. Its entries carry an extra field `BACKUP_TARGET`. Which target **failed**
   (the entry with priority `err`)? → `q5`.
6. Write a message `student was here` to the journal yourself, with the
   tag `e18` and priority **warning**.
7. Limit the journal to **100M** of disk space. Use a **drop-in** file in
   `/etc/systemd/journald.conf.d/` (don't edit `journald.conf`), then
   restart journald.
8. How much disk space does the journal use now? Save the output of the
   command → `q8`.
14. Let journalctl itself **search** the messages of `kata-billing` for
    `retry` (no `grep`). Save the message texts → `q14`.
15. `/usr/local/bin/kata-e18-job` prints its progress to stdout and knows
    nothing about logging. Run it so that its output goes **into the
    journal** with the tag `e18job`.
16. Add `Storage=persistent` to your journald drop-in from task 7 and
    restart journald. (Debian already creates `/var/log/journal`, which
    makes the default `auto` persistent too. Writing it down makes the
    choice explicit.)

## The kernel log (dmesg)

`~/practice/e18/dmesg.log` is the raw kernel log of a crashed server. `dmesg`
can read it like the live kernel buffer: `dmesg -F FILE`.

9. How many messages have exactly the level **err**? → `q9`.
10. Which **process** (name) did the OOM killer kill? → `q10`.
11. Which **disk** (e.g. `sda`) reported I/O errors? → `q11`.
12. How many times did the network link of `eth0` go **down**? → `q12`.
13. On a live server: the command that **follows** new kernel messages
    with **human-readable timestamps** → `q13`.

Bonus (not checked): look at this machine's real kernel log with
`sudo dmesg -T | tail`. It's the log of your own computer's kernel, since
containers share the host's kernel.

When you are done: `kata check e18`. Stuck? `kata hint e18`.
