# Solution: kernel, boot and time

```bash
A=~/answers/e20

uname -r > $A/q1                                                  # 1
tr ' ' '\n' < /proc/cmdline | sed -n 's/^root=//p' > $A/q2        # 2
lsmod | awk '$1 == "bridge" {print $2}' > $A/q3                   # 3
sysctl -n net.ipv4.ip_forward vm.swappiness > $A/q4               # 4
grep -c ^processor /proc/cpuinfo > $A/q5                          # 5

sudo tee /etc/sysctl.d/90-kata.conf > /dev/null <<'EOF2'          # 6
# kata: less swapping, SYN flood protection
vm.swappiness = 10
net.ipv4.tcp_syncookies = 1
EOF2

systemctl get-default > $A/q7                                     # 7
systemd-analyze blame | awk 'NR == 1 {print $2}' > $A/q8          # 8

sed -i 's/^GRUB_TIMEOUT=.*/GRUB_TIMEOUT=10/' ~/practice/e20/grub  # 9
sed -i 's/^GRUB_CMDLINE_LINUX="\(.*\)"/GRUB_CMDLINE_LINUX="\1 net.ifnames=0"/' ~/practice/e20/grub
grep ^GRUB_ ~/practice/e20/grub

echo 'sudo update-grub' > $A/q10                                  # 10
echo 'sudo grub2-mkconfig -o /boot/grub2/grub.cfg' > $A/q11       # 11
echo 'systemd.unit=rescue.target' > $A/q12                        # 12

sudo timedatectl set-timezone Europe/Stockholm                    # 13
timedatectl
date +%z > $A/q14                                                 # 14
date -u -d @1700000000 '+%F %T' > $A/q15                          # 15
TZ=America/New_York date -d '2025-07-01 12:00 UTC' '+%F %H:%M' > $A/q16   # 16

echo 'server 192.0.2.123 iburst' | sudo tee /etc/chrony/sources.d/kata.sources   # 17
sudo chronyc reload sources
chronyc -n sources
date -d '2028-03-01 -1 day' +%F > $A/q18                          # 18: 2028-02-29 (leap year)
LC_ALL=C date -d 2000-01-01 +%A > $A/q19                          # 19: Saturday
```

`GRUB_CMDLINE_LINUX` is used for **every** boot entry, including recovery.
`GRUB_CMDLINE_LINUX_DEFAULT` is only used for the normal entries, which is
why `quiet splash` lives there.
