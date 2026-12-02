# Solution: journalctl and dmesg

```bash
A=~/answers/e18
cd ~/practice/e18

sudo journalctl -u kata-billing                               # read it first
sudo journalctl -q -u kata-billing -p err -o cat | wc -l > $A/q1        # 1
sudo journalctl -q -u kata-billing -p err -o cat \
    | grep -oE 'invoice [0-9]+' | awk '{print $2}' | sort -u > $A/q2    # 2
systemctl show -p ExecMainStatus --value kata-billing > $A/q3           # 3: 3

sudo journalctl -t kata-backup -n 2 -o cat > $A/q4                     # 4
sudo journalctl -t kata-backup -p err -o verbose                       # 5: all fields
sudo journalctl -t kata-backup -p err -o json | jq -r .BACKUP_TARGET > $A/q5

logger -t e18 -p user.warning 'student was here'                       # 6
sudo journalctl -t e18 -p warning

sudo mkdir -p /etc/systemd/journald.conf.d                             # 7
printf '[Journal]\nSystemMaxUse=100M\nStorage=persistent\n' | sudo tee /etc/systemd/journald.conf.d/size.conf   # 7 + 16
sudo systemctl restart systemd-journald

journalctl --disk-usage > $A/q8                                        # 8
sudo journalctl -q -u kata-billing -g retry -o cat > $A/q14            # 14
systemd-cat -t e18job /usr/local/bin/kata-e18-job                      # 15
sudo journalctl -t e18job

dmesg -F dmesg.log -x | less                                           # overview with levels
dmesg -F dmesg.log --level=err | wc -l > $A/q9                         # 9: 5
grep 'Killed process' dmesg.log                                        # 10
grep 'Killed process' dmesg.log | grep -oE '\(([^)]+)\)' | head -1 | tr -d '()' > $A/q10
grep 'I/O error' dmesg.log | grep -oE 'dev sd[a-z]+' | sort -u | awk '{print $2}' > $A/q11   # 11
grep -c 'eth0: NIC Link is Down' dmesg.log > $A/q12                    # 12: 2
echo 'sudo dmesg -Tw' > $A/q13                                         # 13 (or: journalctl -kf)
```

**What happened to the database server:** at ~3011 s the disk `sdb` started
returning read and write errors (failing disk or controller), which broke
the ext4 filesystem on `sdb1`. Later (~5120 s) `postgres` used ~6.8 GB of
RSS on an 8 GB machine and the OOM killer killed it. Two separate problems:
replace the disk, then look at postgres' memory settings.
