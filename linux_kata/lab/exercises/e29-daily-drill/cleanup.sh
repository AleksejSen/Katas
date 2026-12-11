#!/usr/bin/env bash
# Stop the e29 service and programs, and remove the web02 host
systemctl disable --now kata-e29-api &>/dev/null
rm -f /etc/systemd/system/kata-e29-api.service && systemctl daemon-reload
pkill -x kata-leak; pkill -x kata-live; pkill -x kata-sync; pkill -x kata-db29; pkill -x kata-web29
[[ -f /run/kata-web02-sshd.pid ]] && kill "$(cat /run/kata-web02-sshd.pid)" 2>/dev/null
ip netns del web02 2>/dev/null; ip link del veth-w29 2>/dev/null
true
