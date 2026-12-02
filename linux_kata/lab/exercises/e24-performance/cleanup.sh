#!/usr/bin/env bash
# Stop the misbehaving processes of e24
id e24svc &>/dev/null && pkill -9 -u e24svc 2>/dev/null
rm -rf /var/lib/kata-e24
true
