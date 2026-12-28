#!/bin/bash
echo "=== WareHub Report ==="
echo "Date: $(date '+%F %T')"
echo "Uptime: $(uptime -p)"
echo ""
echo "=== Disk usage (/) ==="
df -h /
