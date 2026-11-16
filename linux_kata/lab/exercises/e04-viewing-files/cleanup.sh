#!/usr/bin/env bash
# Stop the live.log writer
pkill -f kata-e04-writer 2>/dev/null || true
