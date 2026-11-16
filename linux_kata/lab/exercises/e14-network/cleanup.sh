#!/usr/bin/env bash
# Stop kata-web
id e14svc &>/dev/null && pkill -9 -u e14svc 2>/dev/null || true
