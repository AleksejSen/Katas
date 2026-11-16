#!/usr/bin/env bash
# Stop the processes started by setup.sh
id e13svc &>/dev/null && pkill -9 -u e13svc 2>/dev/null || true
