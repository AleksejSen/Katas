# Kernel, boot and time

**Scenario:** a server is about to get a new kernel parameter, a tuned
`sysctl` setting, a longer boot menu timeout and a fixed time zone and
NTP server. First find out what kernel it runs, how it booted and what its
current settings are.

Practice files: `~/practice/e20/` · Answers: `~/answers/e20/`

A container has **no kernel of its own**: it shares the host's kernel.
So `uname -r`, `lsmod` and `/proc/cmdline` show **your computer's** kernel,
`/proc/sys` is read-only (changing it would change your computer), and
there is no GRUB. The GRUB tasks use a copy of a real `/etc/default/grub`.

---

## The kernel

1. The kernel **release** (e.g. `6.8.0-49-generic`) → `q1`.
2. The value of the `root=` parameter from the **kernel command line** the
   machine was booted with (everything after `root=`) → `q2`.
3. The **size** (in bytes, as `lsmod` shows it) of the loaded module
   `bridge` → `q3`.
4. The current values of `net.ipv4.ip_forward` and `vm.swappiness`, one
   per line, in that order → `q4`.
5. The number of CPUs, counted from `/proc/cpuinfo` → `q5`.
6. Create `/etc/sysctl.d/90-kata.conf`, which sets `vm.swappiness` to `10`
   and `net.ipv4.tcp_syncookies` to `1` at boot. (Applying it here fails
   because `/proc/sys` is read-only. On a real server you would run
   `sudo sysctl --system`.)

## Boot

7. The **default target** this machine boots into → `q7`.
8. Which **unit** took the longest to start at boot? → `q8`.
9. Edit `~/practice/e20/grub` (a copy of `/etc/default/grub`): show the
   boot menu for **10 seconds** (`GRUB_TIMEOUT`), and add the kernel
   parameter `net.ifnames=0` to `GRUB_CMDLINE_LINUX`, **after** the
   parameter that is already there.
10. The command that **regenerates** `grub.cfg` after such a change on
    **Ubuntu/Debian** → `q10`.
11. ... and on **RHEL/Rocky/Fedora** (BIOS boot, full command with `-o`) → `q11`.
12. In the GRUB menu you press `e` to edit the boot entry. Which **kernel
    parameter** do you append to the `linux` line to boot into
    **rescue mode** (systemd's rescue target)? → `q12`.

## Time

13. Set the time zone of this machine to **Europe/Stockholm**.
14. The current **UTC offset** of Stockholm, as `date +%z` prints it
    (e.g. `+0100`) → `q14`.
15. A log line has the Unix timestamp `1700000000`. Convert it to UTC in
    the format `YYYY-MM-DD HH:MM:SS` → `q15`.
16. A meeting is at `2025-07-01 12:00` **UTC**. What time is that in
    `America/New_York`, format `YYYY-MM-DD HH:MM`? → `q16`.
17. Make **chrony** also use the NTP server `192.0.2.123` (with the `iburst`
    option) via a new file `/etc/chrony/sources.d/kata.sources`. Load it
    **without restarting** chrony and check that it shows up in the
    source list. (It won't actually sync: that address doesn't exist.)
18. Which date is the **last day of February 2028**? Let `date` work it
    out from "the 1st of March minus one day", format `YYYY-MM-DD` → `q18`.
19. On which **weekday** (full English name, e.g. `Monday`) was
    `2000-01-01`? → `q19`.

When you are done: `kata check e20`. Stuck? `kata hint e20`.
