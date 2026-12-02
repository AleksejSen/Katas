#!/usr/bin/env bash
# Unmount, remove the LVM volume group and detach the loop devices of e21.
# Loop devices belong to the host kernel and would outlive the container.
D=/srv/kata-disks
umount /srv/kata-www 2>/dev/null
umount /mnt/data /mnt/lvdata 2>/dev/null
if command -v vgs &>/dev/null && vgs vgkata &>/dev/null; then
    vgchange -an vgkata &>/dev/null
    vgremove -fy vgkata &>/dev/null
fi
for img in $D/*.img; do
    [[ -e $img ]] || continue
    for dev in $(losetup -j "$img" -O NAME -n 2>/dev/null); do
        pvremove -ffy "$dev" &>/dev/null
        losetup -d "$dev" 2>/dev/null
    done
done
sed -i -e '\#[[:space:]]/mnt/data[[:space:]]#d' -e '\#[[:space:]]/mnt/lvdata[[:space:]]#d' /etc/fstab
systemctl daemon-reload 2>/dev/null
true
