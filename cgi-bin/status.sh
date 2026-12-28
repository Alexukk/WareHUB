#!/bin/bash
set -f
source /opt/warehouse/lib/common.sh

html_head "System Status"

echo "<h2>Date &amp; Uptime</h2>"
echo "<pre>"
date '+%F %T' | html_escape
uptime | html_escape
echo "</pre>"

echo "<h2>Disk Usage (/)</h2>"
echo "<pre>"
df -h / | html_escape
echo "</pre>"

echo "<h2>Listening TCP Ports</h2>"
echo "<pre>"
ss -tln | html_escape
echo "</pre>"

html_foot
