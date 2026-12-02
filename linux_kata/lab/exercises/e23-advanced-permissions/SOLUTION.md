# Solution: sudoers, ACLs, umask, attributes, capabilities

```bash
A=~/answers/e23

# 1. (interactive: sudo visudo -f /etc/sudoers.d/ops)
echo '%ops ALL=(root) NOPASSWD: /usr/bin/systemctl restart kata-web' | sudo tee /etc/sudoers.d/ops
sudo chmod 440 /etc/sudoers.d/ops
sudo visudo -c
sudo -l -U alice

# 2.
echo 'bob ALL=(www-data) ALL' | sudo tee /etc/sudoers.d/bob && sudo chmod 440 /etc/sudoers.d/bob
sudo -l -U bob

# 3-4.
sudo -l -U carol | tee $A/q3
sudo sed -i 's#, /usr/bin/less /var/log/syslog##' /etc/sudoers.d/legacy
sudo visudo -c
sudo -l -U carol

# 5. ACLs
sudo setfacl -R -m u:bob:rX /srv/e23/reports     # dir: r-x, files: r-- (capital X)
sudo setfacl -d -m u:bob:r /srv/e23/reports
# NOT: sudo setfacl -m u:bob:r /srv/e23/reports/*.txt
#      YOUR shell expands the *, and you can't list the 750 directory,
#      so setfacl gets the literal name '*.txt'. sudo sh -c '...' would work.
getfacl /srv/e23/reports
ls -ld /srv/e23/reports                 # drwxr-x---+  (the + means: has an ACL)
sudo -u bob cat /srv/e23/reports/jan.txt

# 6.
getfacl /srv/e23/acl-mask.txt           # user:alice:rw-   #effective:r--
echo r-- > $A/q6

# 7.
echo 027 > $A/q7                        # 666-027 → 640, 777-027 → 750
echo 'umask 027' >> ~/.bashrc

# 8.
lsattr /srv/e23/motd.txt                # ----i---------e-- : immutable
echo i > $A/q8
sudo chattr -i /srv/e23/motd.txt
echo 'maintenance tonight' | sudo tee /srv/e23/motd.txt

# 9.
sudo chattr +a /srv/e23/audit.log
echo 'line 1' | sudo tee -a /srv/e23/audit.log  # works
echo 'oops'   | sudo tee /srv/e23/audit.log     # Operation not permitted
lsattr /srv/e23/audit.log

# 10.
kata-ping -c1 127.0.0.1                         # fails: no permission for raw sockets
sudo setcap cap_net_raw+ep /usr/local/bin/kata-ping
getcap /usr/local/bin/kata-ping
kata-ping -c1 127.0.0.1

# 11.
getcap -r /usr 2>/dev/null | awk '{print $1}' | sort > $A/q11

# 12.
find /usr/local -perm -4000 -type f | tee $A/q12
sudo chmod u-s /usr/local/bin/kata-find
# 13.
getfacl /srv/e23/shared/old.txt
sudo setfacl -b /srv/e23/shared/old.txt   # remove all extended entries
ls -l /srv/e23/shared/old.txt             # no + any more
# 14.
sudo chgrp ops /srv/e23/shared
sudo chmod g+s /srv/e23/shared            # drwxr-sr-x
sudo touch /srv/e23/shared/new.txt && ls -l /srv/e23/shared/new.txt   # group ops, created by root
```

Why a setuid `find` is a root shell for everyone:
`kata-find . -exec /bin/sh -p \; -quit` runs a shell with the effective
UID 0. The same goes for every program that can start other programs or
write files (editors, pagers, interpreters, `cp`, `tar` ...). See
GTFOBins for the full list.
