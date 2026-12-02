# Learn: disks, partitions, filesystems, mounts and LVM

The layers, bottom to top:

```
disk (/dev/sda, /dev/nvme0n1, /dev/vda, /dev/loop0)
 └─ partition table (GPT or MBR) → partitions (/dev/sda1, /dev/nvme0n1p1)
     └─ [optional] LVM: physical volume → volume group → logical volume
     └─ [optional] RAID (mdadm), encryption (LUKS)
         └─ filesystem (ext4, xfs, btrfs, vfat) or swap
             └─ mounted on a directory (/, /home, /mnt/data)
```

---

## 1. Looking: what disks and filesystems exist?

```bash
lsblk                       # tree of disks, partitions, LVM, mount points
lsblk -f                    # + filesystem type, label, UUID, free space
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
lsblk -b                    # sizes in bytes
sudo blkid                  # UUID, LABEL, TYPE of every block device
sudo blkid -s UUID -o value /dev/sdb1    # just the UUID
findmnt                     # mounted filesystems as a tree
findmnt /mnt/data           # what is mounted there
findmnt -no SOURCE,FSTYPE /  # -n no header, -o columns
df -hT                      # mounted filesystems: type, size, used, free
cat /proc/partitions
sudo fdisk -l               # all partition tables
```

Device names: `sd*` (SATA/SAS/USB/most VMs), `nvme0n1` + `p1` (NVMe),
`vd*` (virtio VMs), `xvd*` (Xen/older AWS), `loop*` (files as disks),
`dm-*` (device-mapper: LVM, LUKS). Names can change between boots, so use
**UUIDs** or labels in configuration. `ls -l /dev/disk/by-uuid/` shows the
links.

## 2. Partition tables: GPT and MBR

| | GPT | MBR (msdos) |
|---|---|---|
| max disk | 9.4 ZB | 2 TiB |
| partitions | 128 | 4 primary (or 3 + extended with logical) |
| boot | UEFI (BIOS with a bios_grub partition) | BIOS |
| backup copy | yes (end of disk) | no |

Use **GPT** for anything new.

### fdisk (interactive)

```bash
sudo fdisk /dev/sdb
#  g   new empty GPT table        o   new MBR table
#  n   new partition (Enter = defaults, size like +100M or +10G)
#  t   change type (L lists them: 20 Linux filesystem, 19 Linux swap, 30 Linux LVM, 1 EFI)
#  p   print       d   delete       w   write and quit       q   quit WITHOUT saving
```

### sfdisk (scriptable)

```bash
printf 'label: gpt\n,100MiB,L\n,,S\n' | sudo sfdisk /dev/sdb   # start,size,type per line; empty = default
sudo sfdisk -l /dev/sdb            # list
sudo sfdisk -d /dev/sdb > sdb.dump # dump the table...
sudo sfdisk /dev/sdc < sdb.dump    # ...and copy it to another disk
sudo sfdisk -J /dev/sdb            # JSON
```

Type shortcuts: `L` Linux filesystem, `S` swap, `V` LVM, `U` EFI system.

### parted

```bash
sudo parted /dev/sdb print
sudo parted -s /dev/sdb mklabel gpt
sudo parted -s /dev/sdb mkpart data ext4 1MiB 100MiB
sudo parted -s /dev/sdb mkpart swap linux-swap 100MiB 100%
sudo parted /dev/sdb resizepart 2 100%     # grow a partition (cloud disk got bigger)
```

After changing a disk that's in use, tell the kernel: `sudo partprobe
/dev/sdb`. Grow the last partition of a cloud VM's disk with `sudo growpart
/dev/sda 1` (cloud-guest-utils).

## 3. Loop devices: a file as a disk

```bash
truncate -s 1G disk.img                    # sparse file: takes no space until written
sudo losetup -f --show disk.img            # attach to the first free loop device, print it
sudo losetup -P -f --show disk.img         # -P: also create devices for its partitions (loop0p1 ...)
losetup -a                                 # list
losetup -j disk.img                        # which device is this file on?
sudo losetup -d /dev/loop3                 # detach
sudo mount -o loop disk.img /mnt           # attach + mount in one step
```

Useful for disk images, ISO files (`mount -o loop,ro x.iso /mnt`) and
practice. (In this lab, partition devices like `/dev/loop0p1` aren't
created, because there is no udev. That's why task 3 works on the image
file directly.)

## 4. Filesystems

```bash
sudo mkfs.ext4 -L data /dev/sdb1           # ext4 with a label
sudo mkfs.xfs -L data /dev/sdb1            # xfs (RHEL default; min ~300 MB)
sudo mkfs.vfat -F 32 -n EFI /dev/sdb1      # FAT32 (EFI partitions, USB sticks)
sudo mkswap -L swap /dev/sdb2              # swap
sudo wipefs -a /dev/sdb1                   # remove old signatures
```

| | ext4 | xfs | btrfs |
|---|---|---|---|
| default on | Debian, Ubuntu | RHEL, Rocky | Fedora, SUSE |
| grow | online and offline | **online only** (`xfs_growfs`) | online |
| shrink | **offline** (`resize2fs`) | **no** | online |
| repair | `e2fsck` | `xfs_repair` | `btrfs check` |
| label | `e2label` / `tune2fs -L` | `xfs_admin -L` | `btrfs filesystem label` |

```bash
sudo tune2fs -l /dev/sdb1 | less           # ext4 details: UUID, mount count, features
sudo tune2fs -L newlabel /dev/sdb1
sudo tune2fs -m 1 /dev/sdb1                # reserved blocks for root: 5% → 1%
sudo xfs_info /mnt/data
```

## 5. Mounting

```bash
sudo mount /dev/sdb1 /mnt/data             # type is detected
sudo mount -t ext4 -o ro,noexec /dev/sdb1 /mnt/data
sudo mount UUID=3f1e... /mnt/data
sudo mount -o remount,rw /                 # change options of a mounted fs
sudo umount /mnt/data                      # (umount, not unmount)
sudo mount --bind /srv/www /var/www        # show a directory in a second place
```

`umount: target is busy`: some process has a file open or its working
directory there. Find it with `sudo lsof +D /mnt/data` or `sudo fuser -vm
/mnt/data`. Leave the directory yourself (`cd /`).

Common options: `defaults` (= rw,suid,dev,exec,auto,nouser,async), `ro`,
`noexec`, `nosuid`, `nodev`, `noatime`, `nofail` (don't stop the boot if
it's missing), `x-systemd.automount` (mount on first access), `_netdev`
(network filesystem: wait for the network).

## 6. `/etc/fstab`

One line per filesystem to mount at boot, six fields:

```
# <what>                                  <where>     <type> <options>        <dump> <pass>
UUID=3f1e2a9c-55d1-4c1e-9d0b-2b7d1f0c8e11 /           ext4   errors=remount-ro 0     1
UUID=9a7c55e0-1b2f-4f4e-8b3d-6e0f9b7a2c44 /mnt/data   ext4   defaults,nofail   0     2
LABEL=swap                                none        swap   sw                0     0
/dev/vgkata/lvdata                        /srv        xfs    defaults          0     0
nfs01:/export/home                        /home       nfs    defaults,_netdev  0     0
tmpfs                                     /tmp        tmpfs  size=1G,mode=1777 0     0
```

- **what**: `UUID=` (best), `LABEL=`, `/dev/mapper/vg-lv` (LVM names are
  stable), never plain `/dev/sdb1`.
- **pass**: fsck order at boot: `1` = root, `2` = others, `0` = never (xfs
  and network filesystems: 0).

**A broken fstab can stop the machine from booting** (you end up in
emergency mode). Always test before you reboot:

```bash
sudo findmnt --verify          # syntax, unknown UUIDs, missing mount points
sudo systemctl daemon-reload   # systemd generates .mount units from fstab
sudo mount -a                  # mount everything not yet mounted: errors show up now, not at boot
```

## 7. Checking and repairing

```bash
sudo umount /dev/sdb1          # NEVER fsck a mounted filesystem
sudo e2fsck -f /dev/sdb1       # -f: check even if marked clean; asks before each fix
sudo e2fsck -fy /dev/sdb1      # fix everything without asking
sudo e2fsck -fn /dev/sdb1      # check only, change nothing (exit 0 = clean)
sudo fsck /dev/sdb1            # front end: picks e2fsck / fsck.vfat / ...
sudo xfs_repair /dev/sdb1      # xfs (xfs_repair -n: check only)
```

The root filesystem can't be unmounted, so it is checked at boot
(`fsck.mode=force` on the kernel command line, or from a rescue system).
Files that fsck finds without a name end up in `lost+found/`.

## 8. LVM: Logical Volume Manager

LVM adds a flexible layer between disks and filesystems:

```
 /dev/sdb        /dev/sdc          physical volumes (PV): disks or partitions
     └──────┬────────┘
         vgkata                    volume group (VG): a pool of space (in extents, 4 MiB)
     ┌──────┴────────┐
  lvdata           lvlogs          logical volumes (LV): /dev/vgkata/lvdata = /dev/mapper/vgkata-lvdata
  (ext4)           (xfs)
```

What you get: volumes bigger than one disk, growing **online**, adding
disks to a pool, moving data off a disk while it's in use (`pvmove`),
snapshots.

```bash
# create
sudo pvcreate /dev/sdb /dev/sdc
sudo vgcreate vgkata /dev/sdb /dev/sdc
sudo lvcreate -L 300M -n lvdata vgkata          # fixed size
sudo lvcreate -l 100%FREE -n lvlogs vgkata      # all that's left (-l = extents or %)
sudo mkfs.ext4 /dev/vgkata/lvdata

# look
sudo pvs  /  sudo vgs  /  sudo lvs              # short overviews
sudo pvdisplay / vgdisplay / lvdisplay          # long
sudo lvs -o +devices                            # which PVs an LV lives on

# grow
sudo lvextend -r -L +60M vgkata/lvdata          # -r: grow the filesystem too (resize2fs / xfs_growfs)
sudo lvextend -r -l +100%FREE vgkata/lvdata     # take everything that's free
sudo vgextend vgkata /dev/sdd                   # VG full? add a disk (pvcreate it first)

# without -r: two steps
sudo lvextend -L +60M vgkata/lvdata
sudo resize2fs /dev/vgkata/lvdata               # ext4 (online is fine)
sudo xfs_growfs /mnt/data                       # xfs (takes the MOUNT POINT)

# shrink (ext4 only, offline, risky: back up first)
sudo umount /mnt/data
sudo lvreduce -r -L 200M vgkata/lvdata

# snapshot
sudo lvcreate -s -L 50M -n lvdata-snap vgkata/lvdata

# remove
sudo umount /mnt/data && sudo lvremove vgkata/lvdata
sudo vgremove vgkata && sudo pvremove /dev/sdb /dev/sdc

# retire a disk
sudo pvmove /dev/sdb && sudo vgreduce vgkata /dev/sdb
```

The classic "disk full" fix on an LVM server: `vgs` (free space in the
VG?) → if none, add a disk and `vgextend` → `lvextend -r`. No downtime.

## 9. Swap

```bash
swapon --show              # active swap
free -h
sudo mkswap /dev/sdb2 && sudo swapon /dev/sdb2
# swap file:
sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile
sudo mkswap /swapfile && sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
sudo swapoff /swapfile
```

(Don't `swapon` in this lab: swap is global to the kernel, so it would
add swap to your computer.)

## Cheat sheet

**Look**

| Command | Does |
|---|---|
| `lsblk -f` | tree + fs, label, UUID |
| `blkid` | UUID/LABEL/TYPE |
| `findmnt` / `findmnt DIR` | mounts |
| `df -hT` | usage + type |
| `fdisk -l` / `sfdisk -l` | partition tables |

**Partition and format**

| Command | Does |
|---|---|
| `fdisk DEV` | interactive (g, n, t, w) |
| `sfdisk DEV <<< 'label: gpt ...'` | scripted |
| `parted -s DEV mklabel gpt mkpart ...` | scripted |
| `partprobe` / `growpart DEV N` | reread / grow partition |
| `mkfs.ext4 -L L DEV` / `mkfs.xfs` | filesystem |
| `mkswap` / `swapon` | swap |
| `losetup -f --show FILE` / `-d` | loop device |

**Mount**

| Command | Does |
|---|---|
| `mount DEV DIR` / `umount DIR` | (un)mount |
| `mount -o remount,ro DIR` | change options |
| `/etc/fstab` | at boot: what where type opts dump pass |
| `findmnt --verify` / `mount -a` | test fstab |
| `lsof +D DIR` / `fuser -vm DIR` | why busy |

**Repair**

| Command | Does |
|---|---|
| `e2fsck -f` / `-fy` / `-fn` | ext4: ask / fix all / check only |
| `xfs_repair` / `-n` | xfs |
| `tune2fs -l` | ext4 details |

**LVM**

| Command | Does |
|---|---|
| `pvcreate` / `vgcreate VG PVs` / `lvcreate -L S -n LV VG` | create |
| `pvs` / `vgs` / `lvs` | overview |
| `lvextend -r -L +S VG/LV` | grow LV + fs |
| `vgextend VG PV` | add a disk |
| `resize2fs` / `xfs_growfs` | grow fs by hand |
| `pvmove PV` + `vgreduce` | retire a disk |
