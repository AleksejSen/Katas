#!/usr/bin/env bash
# Stop the listeners of challenge 06 (they would block ports for other tasks)
pkill -9 -f '/var/tmp/.font-cache/' 2>/dev/null
pkill -9 -f /opt/svc/ 2>/dev/null
pkill -9 -f 'http.server 8080' 2>/dev/null
true
