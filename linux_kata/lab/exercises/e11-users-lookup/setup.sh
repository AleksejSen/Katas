#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
for u in kate leo mia nina omar svc-backup; do userdel -r "$u" &>/dev/null || true; done
for g in e11devs e11ops e11audit; do groupdel "$g" &>/dev/null || true; done

groupadd -g 3001 e11devs
groupadd -g 3002 e11ops
groupadd -g 3003 e11audit
useradd -m -u 2001 -s /bin/bash -c "Kate Karlsson,Room 4,555-0101," -G e11devs,e11ops kate
useradd -m -u 2002 -s /bin/sh   -c "Leo Lind" -G e11devs leo
useradd -m -u 2003 -s /bin/bash -c "Mia Moberg" -g e11ops mia
useradd -m -u 2004 -s /bin/bash -c "Nina Nord" -G e11audit nina
# omar is broken on purpose (part 2): shell not installed, no home, wrong name
useradd -M -u 2005 -s /bin/zsh -c "Omar Typo" omar
useradd -r -u 990 -s /usr/sbin/nologin -d /var/backups -c "Backup service" svc-backup
for u in kate leo mia nina omar; do echo "$u:Kata-$u-2024" | chpasswd; done
chage -M 90 -W 7 kate
passwd -l nina >/dev/null
echo 'leo ALL=(root) NOPASSWD: /usr/bin/systemctl restart nginx' > /etc/sudoers.d/e11-leo
chmod 440 /etc/sudoers.d/e11-leo

give_to_student
