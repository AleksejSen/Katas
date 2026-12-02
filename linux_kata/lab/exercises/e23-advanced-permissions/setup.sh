#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
S=/srv/e23
[[ -d $S ]] && chattr -R -i -a $S 2>/dev/null
rm -rf $S /etc/sudoers.d/ops /etc/sudoers.d/bob /etc/sudoers.d/legacy /usr/local/bin/kata-ping /usr/local/bin/kata-find
sed -i '/^umask /d' /home/student/.bashrc

getent group ops >/dev/null || groupadd ops
for u in alice bob carol; do ensure_user $u; done
usermod -aG ops alice

# An old sudo rule with a hole in it
cat > /etc/sudoers.d/legacy <<'SUDO'
# log access for the helpdesk (added 2019)
carol ALL=(root) NOPASSWD: /usr/bin/tail /var/log/*, /usr/bin/less /var/log/syslog
SUDO
chmod 440 /etc/sudoers.d/legacy

mkdir -p $S/reports $S/shared
for m in jan feb mar; do echo "revenue report $m" > $S/reports/$m.txt; done
chmod 750 $S/reports && chmod 640 $S/reports/*.txt
echo "ACL quiz" > $S/acl-mask.txt
chmod 640 $S/acl-mask.txt
setfacl -m u:alice:rw-,m::r-- $S/acl-mask.txt

echo "handover notes" > $S/shared/old.txt
setfacl -m u:alice:rw-,u:carol:r--,g:ops:rw- $S/shared/old.txt
echo "Welcome to cloud-vm-01" > $S/motd.txt
chattr +i $S/motd.txt
: > $S/audit.log

# ping without its capability, and a dangerous setuid copy of find
cp /usr/bin/ping /usr/local/bin/kata-ping && setcap -r /usr/local/bin/kata-ping 2>/dev/null
chmod 755 /usr/local/bin/kata-ping
cp /usr/bin/find /usr/local/bin/kata-find && chmod 4755 /usr/local/bin/kata-find
give_to_student
