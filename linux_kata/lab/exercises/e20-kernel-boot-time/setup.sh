#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
rm -f /etc/sysctl.d/90-kata.conf /etc/chrony/sources.d/kata.sources
chronyc reload sources &>/dev/null
timedatectl set-timezone Etc/UTC

# A copy of a server's /etc/default/grub to edit
cat > $P/grub <<'GRUB'
# If you change this file, run 'update-grub' afterwards to update
# /boot/grub/grub.cfg.
# For full documentation of the options in this file, see:
#   info -f grub -n 'Simple configuration'

GRUB_DEFAULT=0
GRUB_TIMEOUT_STYLE=hidden
GRUB_TIMEOUT=0
GRUB_DISTRIBUTOR=`( . /etc/os-release; echo ${NAME:-Ubuntu} ) 2>/dev/null || echo Ubuntu`
GRUB_CMDLINE_LINUX_DEFAULT="quiet splash"
GRUB_CMDLINE_LINUX="console=ttyS0,115200"

# Uncomment to disable graphical terminal
#GRUB_TERMINAL=console
GRUB
give_to_student
