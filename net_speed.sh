#!/bin/bash

# ==============================================================================
# NETWORK SPEED METRICS
# Reads /proc/net/dev deltas for download/upload. Emits clean JSON for the
# Quickshell bar widget (no bc, no jq):
#   {"interface":"wlan0","downKBs":1234,"upKBs":234,"pingMs":null,"connected":true}
# ==============================================================================

STATH="/proc/net/dev"

# Default-route interface straight from /proc (no `ip` fork).
INTERFACE=$(awk 'NR>1 && $2=="00000000" {print $1; exit}' /proc/net/route)
# Sanitize for safe JSON output (interface names are alnum/-/_/. in practice).
INTERFACE=$(printf '%s' "$INTERFACE" | tr -cd '[:alnum:]._-')
[ -z "$INTERFACE" ] && INTERFACE="unknown"

DOWNS=0
UPS=0

if [ "$INTERFACE" != "unknown" ]; then
  read -r UP1 DOWN1 < <(grep "$INTERFACE" "$STATH" | awk '{print $10, $2}')
  sleep 1
  read -r UP2 DOWN2 < <(grep "$INTERFACE" "$STATH" | awk '{print $10, $2}')
  DOWNS=$(( (DOWN2 - DOWN1) / 1024 ))
  UPS=$(( (UP2 - UP1) / 1024 ))
fi
[ "$DOWNS" -lt 0 ] && DOWNS=0
[ "$UPS" -lt 0 ] && UPS=0

printf '{"interface":"%s","downKBs":%d,"upKBs":%d,"pingMs":null,"connected":%s}\n' \
  "$INTERFACE" "$DOWNS" "$UPS" "$([ "$INTERFACE" != "unknown" ] && echo true || echo false)"
