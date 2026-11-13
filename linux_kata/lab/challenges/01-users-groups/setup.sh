#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

# Start from a clean slate
for u in alice bob carol olduser contractor; do userdel -r "$u" &>/dev/null || true; done
for g in developers ops support legacy; do groupdel "$g" &>/dev/null || true; done

groupadd support
groupadd legacy
useradd -m -s /bin/bash -G support carol
useradd -m -s /bin/bash -c "Old Employee" olduser
echo "old stuff" > /home/olduser/notes.txt
useradd -m -s /bin/bash -c "External Contractor" contractor
echo "contractor:Contract123" | chpasswd
echo "project files" > /home/contractor/work.txt
chown contractor:contractor /home/contractor/work.txt

answers_dir
