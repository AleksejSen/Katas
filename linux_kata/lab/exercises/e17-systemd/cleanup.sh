#!/usr/bin/env bash
# Stop the services this exercise runs (they stay installed)
systemctl stop kata-quotes.service kata-legacy.service kata-cleanup.timer &>/dev/null || true
