#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
D=/srv/kata-disks
read -r L1 L2 < "$STATE/lvm-disks"

check_output q1 "$(findmnt -no FSTYPE /)"                               "1 filesystem type of /"
check_output q2 "$(lsblk -bdno SIZE "$L1")"                             "2 size of $L1 in bytes"

# 3-4: partitions on disk1.img
j=$(sfdisk -J $D/disk1.img 2>/dev/null)
[[ $(jq -r .partitiontable.label <<< "$j" 2>/dev/null) == gpt ]] && pass "3 GPT partition table" || fail "3 GPT partition table"
[[ $(jq '.partitiontable.partitions | length' <<< "$j" 2>/dev/null) == 2 ]] && pass "3 two partitions" || fail "3 two partitions"
[[ $(jq -r '.partitiontable.partitions[0].size' <<< "$j" 2>/dev/null) == 204800 ]] && pass "3 partition 1 is 100 MiB" || fail "3 partition 1 is 100 MiB"
[[ $(jq -r '.partitiontable.partitions[0].type' <<< "$j" 2>/dev/null) == 0FC63DAF-8483-4772-8E79-3D69D8477DE4 ]] && pass "3 partition 1: Linux filesystem" || fail "3 partition 1: Linux filesystem"
[[ $(jq -r '.partitiontable.partitions[1].type' <<< "$j" 2>/dev/null) == 0657FD6D-A4AB-43C4-84E5-0933C84B4F4F ]] && pass "3 partition 2: Linux swap" || fail "3 partition 2: Linux swap"
end=$(jq -r '.partitiontable.partitions[1] | .start + .size' <<< "$j" 2>/dev/null)
last=$(jq -r '.partitiontable.lastlba' <<< "$j" 2>/dev/null)
[[ -n $end && -n $last ]] && (( last - end < 4096 )) && pass "3 partition 2 uses the rest of the disk" || fail "3 partition 2 uses the rest of the disk"
check_output q4 "$(jq -r '.partitiontable.partitions[1].start' <<< "$j" 2>/dev/null)" "4 start sector of partition 2"

# 5-7: filesystem, mount, fstab
dev=$(losetup -j $D/disk2.img -O NAME -n 2>/dev/null | head -n1)
[[ -n $dev ]] && pass "5 disk2.img is attached ($dev)" || fail "5 disk2.img is attached to a loop device"
src=$(findmnt -no SOURCE /mnt/data 2>/dev/null)
[[ -n $dev && $src == "$dev" ]] && pass "5 mounted on /mnt/data" || fail "5 disk2.img mounted on /mnt/data"
[[ $(blkid -s TYPE -o value "$dev" 2>/dev/null) == ext4 ]] && pass "5 ext4" || fail "5 ext4"
[[ $(blkid -s LABEL -o value "$dev" 2>/dev/null) == data ]] && pass "5 label data" || fail "5 label data"
[[ $(cat /mnt/data/hello.txt 2>/dev/null) == "it works" ]] && pass "5 /mnt/data/hello.txt" || fail "5 /mnt/data/hello.txt"
uuid=$(blkid -s UUID -o value "$dev" 2>/dev/null)
line=$(sed 's/#.*//' /etc/fstab | awk '$2 == "/mnt/data"')
read -r f_src f_mp f_type f_opts f_dump f_pass <<< "$line"
[[ -n $uuid && $f_src == "UUID=$uuid" ]] && pass "6 fstab: by UUID" || fail "6 fstab: /mnt/data by UUID=..."
[[ $f_type == ext4 ]] && pass "6 fstab: ext4" || fail "6 fstab: ext4"
[[ ,$f_opts, == *,nofail,* ]] && pass "6 fstab: nofail" || fail "6 fstab: nofail"
[[ $f_pass == 2 ]] && pass "6 fstab: fsck pass 2" || fail "6 fstab: fsck pass 2"
findmnt --verify --tab-file /etc/fstab 2>&1 | grep -A3 '^/mnt/data$' | grep -q '\[E\]' && fail "6 findmnt --verify finds no errors" || pass "6 findmnt --verify finds no errors"
check_output q7 "$uuid"                                                 "7 UUID of the filesystem"

if [[ -n $dev ]]; then
    blocks=$(tune2fs -l "$dev" 2>/dev/null | awk -F: '/^Block count/ {gsub(/ /, "", $2); print $2}')
    res=$(tune2fs -l "$dev" 2>/dev/null | awk -F: '/^Reserved block count/ {gsub(/ /, "", $2); print $2}')
    [[ -n $blocks && -n $res ]] && (( res * 100 / blocks == 1 )) && pass "11 1 % reserved blocks" || fail "11 1 % reserved blocks (tune2fs -m)"
else
    fail "11 1 % reserved blocks (disk2.img not attached)"
fi
[[ $(findmnt -no FSROOT /srv/kata-www 2>/dev/null) == /www && $(findmnt -no SOURCE /srv/kata-www 2>/dev/null) == "$dev"* ]] \
    && pass "12 /mnt/data/www bind-mounted on /srv/kata-www" || fail "12 /mnt/data/www bind-mounted on /srv/kata-www"
[[ ,$(findmnt -no OPTIONS /srv/kata-www 2>/dev/null), == *,ro,* ]] && pass "12 /srv/kata-www is read-only" || fail "12 /srv/kata-www is read-only"
[[ ,$(findmnt -no OPTIONS /mnt/data 2>/dev/null), == *,rw,* ]] && pass "12 /mnt/data is still writable" || fail "12 /mnt/data is still writable"
e2fsck -fn $P/broken.img &>/dev/null && pass "8 broken.img is clean" || fail "8 broken.img is clean (e2fsck -fn)"

# 9-10: LVM
if [[ $(cat "$STATE/lvm") == yes ]]; then
    pvs=$(pvs --noheadings -o pv_name -S vg_name=vgkata 2>/dev/null | tr -d ' ' | sort | tr '\n' ' ')
    [[ $pvs == "$(printf '%s\n' "$L1" "$L2" | sort | tr '\n' ' ')" ]] && pass "9 vgkata on both LVM disks" || fail "9 vgkata on both LVM disks"
    size=$(lvs --noheadings --units m --nosuffix -o lv_size vgkata/lvdata 2>/dev/null | tr -d ' ')
    [[ -n $size ]] && pass "9 LV vgkata/lvdata exists" || fail "9 LV vgkata/lvdata exists"
    [[ $(findmnt -no SOURCE /mnt/lvdata 2>/dev/null) == /dev/mapper/vgkata-lvdata ]] && pass "9 mounted on /mnt/lvdata" || fail "9 mounted on /mnt/lvdata"
    [[ $(findmnt -no FSTYPE /mnt/lvdata 2>/dev/null) == ext4 ]] && pass "9 ext4" || fail "9 ext4"
    [[ ${size%.*} -ge 356 && ${size%.*} -le 364 ]] && pass "10 lvdata is 360 MiB" || fail "10 lvdata is 360 MiB (now: ${size:-none})"
    fs=$(df -BM --output=size /mnt/lvdata 2>/dev/null | tail -n1 | tr -dc 0-9)
    [[ -n $fs ]] && (( fs >= 320 )) && pass "10 the filesystem grew too ($fs MiB)" || fail "10 the filesystem grew too (df shows ${fs:-?} MiB)"
else
    echo "  - 9-10 LVM skipped (no device-mapper in this container)"
fi

finish
