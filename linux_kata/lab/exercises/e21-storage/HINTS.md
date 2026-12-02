# Hints: storage

1. `findmnt -no FSTYPE /` or `df -T /`
2. `lsblk -b /dev/loopN` (`-b` = bytes, `-d` = no children, `-n` = no
   header, `-o SIZE` = only that column)
3. Interactive: `sudo fdisk /srv/kata-disks/disk1.img` (`g` = new GPT,
   `n` = new partition, size `+100M`, `t` = type, `w` = write). Scriptable:
   ```
   printf 'label: gpt\n,100MiB,L\n,,S\n' | sudo sfdisk /srv/kata-disks/disk1.img
   ```
   `L` and `S` are sfdisk's shortcuts for the Linux filesystem and swap types.
   Or `parted`: `mklabel gpt`, `mkpart`, `set 2 swap on`.
4. `sudo sfdisk -l FILE` or `sudo fdisk -l FILE`: the `Start` column.
5. `sudo losetup -f --show FILE` prints the loop device it used.
   `mkfs.ext4 -L LABEL DEV`. `sudo mount DEV DIR`. Writing the file needs
   `sudo tee` (the new filesystem's root belongs to root).
6. `sudo blkid DEV` shows the UUID. The line has six fields:
   `UUID=... /mnt/data ext4 defaults,nofail 0 2`. Append it with
   `sudo tee -a /etc/fstab`. After editing fstab: `sudo systemctl daemon-reload`.
   `sudo findmnt --verify` checks the whole file.
7. `sudo blkid -s UUID -o value DEV`
8. The filesystem must not be mounted. `e2fsck -f FILE` asks before each
   fix; `-y` answers yes to all; `-n` only checks.
9. `pvcreate DEV1 DEV2`, `vgcreate vgkata DEV1 DEV2`,
   `lvcreate -L 300M -n lvdata vgkata`, then `mkfs.ext4 /dev/vgkata/lvdata`
   and mount it. `pvs`, `vgs`, `lvs` show the result.
10. `lvextend -L +60M` grows the volume. Add `-r` (`--resizefs`) and it
    grows the filesystem too. Without `-r` you'd have to run `resize2fs`
    yourself afterwards. `df -h` shows whether the filesystem grew.
11. `tune2fs -m PERCENT DEVICE` works on a mounted filesystem.
    `tune2fs -l DEVICE` shows the block counts.
12. `mount --bind -o ro SRC DEST`. A bind mount shows the same directory
    twice; the read-only flag belongs to the second mount only.
    `findmnt /srv/kata-www` shows the source as `DEVICE[/www]`.
