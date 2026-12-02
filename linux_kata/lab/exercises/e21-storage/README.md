# Storage: disks, partitions, filesystems, fstab and LVM

**Scenario:** new disks were added to the server. Partition one, put a
filesystem on another and mount it permanently, repair a damaged
filesystem, and build an LVM volume that can grow, then grow it while it
is in use.

Practice files: `~/practice/e21/` (start with `disks.txt`) · Answers:
`~/answers/e21/` · Disk work needs root: use `sudo`.

The "disks" are image files in `/srv/kata-disks/`, used through **loop
devices** (`/dev/loopN`). A loop device makes a file look like a disk, and
everything else works as with real disks.

---

## Look around

1. The **filesystem type** of `/` → `q1`.
2. The size **in bytes** of the first LVM disk (see `disks.txt`) → `q2`.

## Partitions

3. Partition `/srv/kata-disks/disk1.img` with a **GPT** partition table:
   - partition 1: **100 MiB**, type **Linux filesystem**
   - partition 2: the **rest** of the disk, type **Linux swap**
4. The **start sector** of partition 2 → `q4`.

## Filesystem and mount

5. Attach `/srv/kata-disks/disk2.img` to a free **loop device**, create an
   **ext4** filesystem on it with the **label** `data`, mount it on
   `/mnt/data`, and create `/mnt/data/hello.txt` containing `it works`.
6. Add a line to `/etc/fstab` so it is mounted at boot: by **UUID**, type
   `ext4`, options `defaults,nofail`, dump `0`, fsck pass `2`. Test it:
   unmount, then `sudo mount -a` (or `sudo mount /mnt/data`) must mount it
   again. Check the file with `findmnt --verify`.
7. The **UUID** of that filesystem → `q7`.

## Tune and bind

11. ext4 reserves 5 % of the blocks for root. On the `data` filesystem
    (a pure data disk), lower that to **1 %** while it stays mounted.
12. Create the directory `/mnt/data/www` and make it **also** visible at
    `/srv/kata-www` with a **bind mount**, **read-only** there.
    Writing via `/mnt/data/www` must still work; writing via
    `/srv/kata-www` must fail.

## Repair

8. `~/practice/e21/broken.img` contains an ext4 filesystem with errors.
   **Check and repair** it until a forced check reports no problems.

## LVM

9. Turn the two LVM disks into **physical volumes**, create the **volume
   group** `vgkata` from both, and in it a **logical volume** `lvdata` of
   **300 MiB** (more than one disk can hold). Put **ext4** on it and mount
   it on `/mnt/lvdata`.
10. `lvdata` is filling up. Grow it by **60 MiB** to 360 MiB, **filesystem
    included**, while it stays mounted.

When you are done: `kata check e21`. Stuck? `kata hint e21`.
`kata start e21` again starts from blank disks.
