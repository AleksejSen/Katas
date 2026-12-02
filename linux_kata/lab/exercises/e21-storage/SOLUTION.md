# Solution: storage

```bash
A=~/answers/e21
D=/srv/kata-disks
cat ~/practice/e21/disks.txt
read -r L1 L2 < <(awk '/LVM disk/ {printf "%s ", $1}' ~/practice/e21/disks.txt)

findmnt -no FSTYPE / > $A/q1                                   # 1: overlay
lsblk -bdno SIZE $L1 > $A/q2                                    # 2: 209715200

# 3-4
printf 'label: gpt\n,100MiB,L\n,,S\n' | sudo sfdisk $D/disk1.img
sudo sfdisk -l $D/disk1.img
sudo sfdisk -J $D/disk1.img | jq '.partitiontable.partitions[1].start' > $A/q4

# 5
DEV=$(sudo losetup -f --show $D/disk2.img)
sudo mkfs.ext4 -L data $DEV
sudo mount $DEV /mnt/data
echo 'it works' | sudo tee /mnt/data/hello.txt
lsblk -f $DEV

# 6-7
UUID=$(sudo blkid -s UUID -o value $DEV)
echo "UUID=$UUID /mnt/data ext4 defaults,nofail 0 2" | sudo tee -a /etc/fstab
sudo systemctl daemon-reload
sudo umount /mnt/data
sudo mount -a
findmnt /mnt/data
sudo findmnt --verify
echo $UUID > $A/q7
# 11-12
sudo tune2fs -m 1 $DEV
sudo tune2fs -l $DEV | grep -i 'reserved block count'
sudo mkdir -p /mnt/data/www /srv/kata-www
sudo mount --bind -o ro /mnt/data/www /srv/kata-www
findmnt /srv/kata-www                       # SOURCE /dev/loopN[/www], OPTIONS ro,...
sudo touch /mnt/data/www/ok                 # works
sudo touch /srv/kata-www/nope               # Read-only file system

# 8
e2fsck -fn ~/practice/e21/broken.img        # only report
e2fsck -fy ~/practice/e21/broken.img        # repair
e2fsck -fn ~/practice/e21/broken.img        # clean now

# 9
sudo pvcreate $L1 $L2
sudo vgcreate vgkata $L1 $L2
sudo lvcreate -L 300M -n lvdata vgkata
sudo mkfs.ext4 -q /dev/vgkata/lvdata
sudo mount /dev/vgkata/lvdata /mnt/lvdata
sudo pvs; sudo vgs; sudo lvs

# 10
sudo lvextend -r -L +60M vgkata/lvdata
sudo lvs vgkata
df -h /mnt/lvdata
```

The file `broken.img` belongs to you, so `e2fsck` needs no `sudo` here.
On a real server the device is root's, and you must **unmount** it
first. Running `fsck` on a mounted filesystem can destroy it.
