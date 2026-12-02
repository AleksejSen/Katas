#!/usr/bin/env bash
# Stop the telemetry sender and the listeners (namespaces and links stay)
pkill -x telemetry 2>/dev/null
pkill -x kata-listener 2>/dev/null
true
