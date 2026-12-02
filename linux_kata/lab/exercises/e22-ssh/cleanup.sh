#!/usr/bin/env bash
# Stop app01's sshd and dashboard, and any tunnels the student left open
[[ -f /run/kata-app01-sshd.pid ]] && kill "$(cat /run/kata-app01-sshd.pid)" 2>/dev/null
pkill -x kata-dashboard 2>/dev/null
pkill -u student -f 'ssh .*-L' 2>/dev/null
true
