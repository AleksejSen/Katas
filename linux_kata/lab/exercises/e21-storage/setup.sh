#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

bash "$(dirname "$0")/cleanup.sh"
fresh_dirs
D=/srv/kata-disks
rm -rf $D && mkdir -p $D /mnt/data /mnt/lvdata /srv/kata-www

# Blank "disks"
truncate -s 300M $D/disk1.img          # to partition
truncate -s 200M $D/disk2.img          # filesystem + mount
truncate -s 200M $D/lvm1.img           # LVM
truncate -s 200M $D/lvm2.img
L1=$(losetup -f --show $D/lvm1.img)
L2=$(losetup -f --show $D/lvm2.img)
echo "$L1 $L2" > "$STATE/lvm-disks"

# LVM needs device-mapper, which lab.sh only passes in when it is safe
if [[ -c /dev/mapper/control ]] && dmsetup version &>/dev/null; then lvm=yes; else lvm=no; fi
echo $lvm > "$STATE/lvm"

cat > $P/disks.txt <<TXT
The disks of this exercise (image files in $D):

  $D/disk1.img   300M   task 3-4: partition it (it's a file: sfdisk/parted work on it directly)
  $D/disk2.img   200M   task 5-7: attach it as a loop device yourself
  $L1            200M   task 9-10: LVM disk 1  (= $D/lvm1.img)
  $L2            200M   task 9-10: LVM disk 2  (= $D/lvm2.img)
TXT
[[ $lvm == no ]] && cat >> $P/disks.txt <<'TXT'

NOTE: device-mapper is not available in this container (your computer uses
LVM or encrypted volumes itself, so lab.sh doesn't share it for safety).
Tasks 9-10 are skipped by the checker. Read the LVM part of LEARN anyway.
TXT

# A small filesystem with errors to repair
B=$P/broken.img
truncate -s 32M $B
mkfs.ext4 -q -F -L broken $B
debugfs -w -R 'mkdir docs' $B &>/dev/null
debugfs -w -R 'write /etc/hostname docs/hostname' $B &>/dev/null
debugfs -w -R 'set_inode_field docs/hostname links_count 7' $B &>/dev/null
debugfs -w -R 'set_super_value free_blocks_count 1' $B &>/dev/null

give_to_student
