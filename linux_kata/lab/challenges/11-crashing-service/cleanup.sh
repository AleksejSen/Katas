#!/usr/bin/env bash
systemctl stop orderd.service &>/dev/null
id legacy &>/dev/null && pkill -9 -u legacy 2>/dev/null
true
