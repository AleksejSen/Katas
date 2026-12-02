#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
systemctl stop kata-billing.service &>/dev/null
systemctl reset-failed kata-billing.service &>/dev/null
rm -rf /etc/systemd/journald.conf.d/kata*.conf /etc/systemd/journald.conf.d/size.conf
systemctl restart systemd-journald

# Start with an empty journal, so counts don't depend on earlier runs
journalctl --rotate -q && journalctl --vacuum-time=1s -q

# A service that logs at different priorities ("<N>" prefix) and then dies
cat > /usr/local/bin/kata-billing <<'SH'
#!/bin/sh
echo "<6>billing run started"
for i in $(seq 1001 1024); do
    case $i in
        1007|1013|1021) echo "<3>payment gateway timeout for invoice $i" ;;
        1016)           echo "<4>slow database query (2.4s) for invoice $i" ;;
        *)              echo "<6>invoice $i charged" ;;
    esac
done
echo "<3>payment gateway timeout for invoice 1013 (retry)"
echo "<4>retry queue is getting long: 3 invoices"
echo "<2>database connection lost, giving up"
exit 3
SH
chmod 755 /usr/local/bin/kata-billing
cat > /etc/systemd/system/kata-billing.service <<'UNIT'
[Unit]
Description=Kata billing run

[Service]
Type=oneshot
ExecStart=/usr/local/bin/kata-billing
UNIT
systemctl daemon-reload
systemctl start kata-billing.service &>/dev/null

# Structured entries with a custom field, like a backup tool would write
entry() {  # entry <priority> <target> <message>
    printf 'MESSAGE=%s\nPRIORITY=%s\nSYSLOG_IDENTIFIER=kata-backup\nBACKUP_TARGET=%s\n' "$3" "$1" "$2" | logger --journald
}
entry 6 nas-01  "backup of /srv to nas-01 finished, 12.4 GB"
entry 6 s3-eu   "backup of /srv to s3-eu finished, 12.4 GB"
entry 3 tape-02 "backup of /srv FAILED: device not ready"
entry 5 -       "backup run finished with 1 error"
entry 6 -       "next backup run scheduled for 02:30"

# A job that only prints to stdout (task 15)
cat > /usr/local/bin/kata-e18-job <<'SH'
#!/bin/sh
for s in fetch transform load; do echo "job step $s done"; done
SH
chmod 755 /usr/local/bin/kata-e18-job
# A kernel log saved from a crashed database server
cat > $P/dmesg.log <<'LOG'
<5>[    0.000000] Linux version 6.8.0-49-generic (buildd@lcy02-amd64-103) (gcc 13.2.0) #49-Ubuntu SMP PREEMPT_DYNAMIC
<6>[    0.000000] Command line: BOOT_IMAGE=/vmlinuz-6.8.0-49-generic root=UUID=3f1e2a9c-55d1-4c1e-9d0b-2b7d1f0c8e11 ro quiet
<6>[    0.004211] DMI: QEMU Standard PC (Q35 + ICH9, 2009), BIOS 1.16.3 04/01/2014
<6>[    0.120000] Memory: 8020152K/8388088K available
<6>[    0.512330] smpboot: Allowing 4 CPUs, 0 hotplug CPUs
<6>[    1.204410] ACPI: Interrupt Controller (APIC)
<6>[    2.301002] scsi 0:0:0:0: Direct-Access     QEMU     QEMU HARDDISK    2.5+ PQ: 0 ANSI: 5
<5>[    2.302114] sd 0:0:0:0: [sda] 104857600 512-byte logical blocks: (53.7 GB/50.0 GiB)
<5>[    2.302877] sd 1:0:0:0: [sdb] 419430400 512-byte logical blocks: (215 GB/200 GiB)
<6>[    2.410556]  sda: sda1 sda2
<6>[    2.411023]  sdb: sdb1
<6>[    3.015632] EXT4-fs (sda2): mounted filesystem 3f1e2a9c-55d1-4c1e-9d0b-2b7d1f0c8e11 ro with ordered data mode
<6>[    4.100120] systemd[1]: systemd 255.4-1ubuntu8 running in system mode
<6>[    5.882041] e1000e 0000:00:19.0 eth0: NIC Link is Up 1000 Mbps Full Duplex, Flow Control: Rx/Tx
<6>[    6.120554] EXT4-fs (sdb1): mounted filesystem 9a7c55e0-1b2f-4f4e-8b3d-6e0f9b7a2c44 r/w with ordered data mode
<4>[  812.330145] TCP: request_sock_TCP: Possible SYN flooding on port 5432. Sending cookies.
<6>[ 1405.002311] nginx[1893]: segfault at 0 ip 000055d4c1a2b3c4 sp 00007ffd1c2e3f40 error 4 in nginx[55d4c1a00000+e1000]
<4>[ 3011.554122] ata2.00: exception Emask 0x0 SAct 0x0 SErr 0x0 action 0x6 frozen
<3>[ 3011.554210] blk_update_request: I/O error, dev sdb, sector 81920344 op 0x0:(READ) flags 0x0 phys_seg 1 prio class 0
<3>[ 3011.601877] blk_update_request: I/O error, dev sdb, sector 81920352 op 0x0:(READ) flags 0x0 phys_seg 1 prio class 0
<6>[ 3012.100004] ata2: hard resetting link
<6>[ 3013.200010] ata2: SATA link up 3.0 Gbps (SStatus 123 SControl 300)
<3>[ 3044.871200] blk_update_request: I/O error, dev sdb, sector 81920360 op 0x1:(WRITE) flags 0x800 phys_seg 1 prio class 0
<2>[ 3044.871950] EXT4-fs error (device sdb1): ext4_find_entry:1683: inode #2: comm postgres: reading directory lblock 0
<3>[ 3044.872004] Buffer I/O error on dev sdb1, logical block 10240045, lost async page write
<6>[ 4820.441100] e1000e 0000:00:19.0 eth0: NIC Link is Down
<6>[ 4826.913222] e1000e 0000:00:19.0 eth0: NIC Link is Up 1000 Mbps Full Duplex, Flow Control: Rx/Tx
<4>[ 5120.118230] postgres invoked oom-killer: gfp_mask=0x140cca(GFP_HIGHUSER_MOVABLE|__GFP_COMP), order=0, oom_score_adj=0
<4>[ 5120.118301] CPU: 2 PID: 2211 Comm: postgres Not tainted 6.8.0-49-generic #49-Ubuntu
<6>[ 5120.118990] Mem-Info:
<6>[ 5120.119400] [  pid  ]   uid  tgid total_vm      rss pgtables_bytes swapents oom_score_adj name
<6>[ 5120.119412] [   2211]   113  2211  1987654  1702311 14209024        0             0 postgres
<6>[ 5120.119430] [   2390]  1000  2390   412000   120774  1200128        0             0 java
<6>[ 5120.119900] oom-kill:constraint=CONSTRAINT_NONE,nodemask=(null),cpuset=/,mems_allowed=0,global_oom,task_memcg=/system.slice/postgresql.service,task=postgres,pid=2211,uid=113
<3>[ 5120.120100] Out of memory: Killed process 2211 (postgres) total-vm:7950616kB, anon-rss:6809244kB, file-rss:0kB, shmem-rss:0kB, UID:113 pgtables:13876kB oom_score_adj:0
<6>[ 5120.391002] oom_reaper: reaped process 2211 (postgres), now anon-rss:0kB, file-rss:0kB, shmem-rss:0kB
<6>[ 6011.000020] e1000e 0000:00:19.0 eth0: NIC Link is Down
<6>[ 6013.100441] e1000e 0000:00:19.0 eth0: NIC Link is Up 1000 Mbps Full Duplex, Flow Control: Rx/Tx
<4>[ 6400.552300] CPU1: Core temperature above threshold, cpu clock throttled (total events = 1)
<6>[ 6402.552900] CPU1: Core temperature/speed normal
LOG
give_to_student
