#!/bin/bash
BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
HOSTS_FILE="$BASE_DIR/data/hosts.txt"

if [ ! -f "$HOSTS_FILE" ]; then
    echo "FAILED: $HOSTS_FILE not found"
    exit 1
fi

while read -r host || [ -n "$host" ]; do
    [ -z "$host" ] && continue
    echo "=== Host: $host ==="
    ping -c 2 -W 2 "$host"
    echo "--- traceroute ---"
    traceroute -n -w 1 -m 5 "$host" 2>&1 || echo "traceroute failed (is it installed?)"
    echo ""
done < "$HOSTS_FILE"
