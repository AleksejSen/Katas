#!/usr/bin/env bash
# Stop anything the e09 scripts may have left running
pkill -u student -f '/practice/e09/' 2>/dev/null
pkill -u student -x sleep 2>/dev/null
exit 0
