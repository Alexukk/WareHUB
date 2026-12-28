#!/bin/bash
set -f
source /opt/warehouse/lib/common.sh

html_head "Low Stock Alerts"

LOG="/opt/warehouse/run/alerts.log"

echo "<h2>Current Low Stock (DB)</h2>"
echo '<table border="1" cellpadding="6" cellspacing="0">'
echo '<tr><th>ID</th><th>Name</th><th>Quantity</th><th>Min Qty</th></tr>'

found=0
while IFS=$'\t' read -r id name qty min_qty; do
    [ -z "$id" ] && continue
    found=1
    safe_name="$(printf '%s' "$name" | html_escape)"
    echo "<tr><td>$id</td><td>$safe_name</td><td>$qty</td><td>$min_qty</td></tr>"
done < <(db_query "SELECT id, name, qty, min_qty FROM products WHERE qty < min_qty ORDER BY id")

echo '</table>'
if [ "$found" -eq 0 ]; then
    echo "<p>No low-stock items right now.</p>"
fi

echo "<h2>Async Alert Events (FIFO Worker Log)</h2>"
echo "<pre>"
if [ -s "$LOG" ]; then
    tail -n 30 "$LOG" | html_escape
else
    echo "No events logged yet."
fi
echo "</pre>"

html_foot
