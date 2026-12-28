#!/bin/bash
set -f
source /opt/warehouse/lib/common.sh

html_head "Inventory"

echo '<table border="1" cellpadding="6" cellspacing="0">'
echo '<tr><th>ID</th><th>Name</th><th>Quantity</th><th>Min Qty</th><th>Status</th><th>Action</th></tr>'

while IFS=$'\t' read -r id name qty min_qty; do
    [ -z "$id" ] && continue
    safe_name="$(printf '%s' "$name" | html_escape)"
    if [ "$qty" -lt "$min_qty" ] 2>/dev/null; then
        status="<strong>LOW</strong>"
    else
        status="OK"
    fi
    echo "<tr><td>$id</td><td>$safe_name</td><td>$qty</td><td>$min_qty</td><td>$status</td><td><a href=\"/cgi-bin/delete.sh?id=$id\" onclick=\"return confirm('Delete this product?');\">Delete</a></td></tr>"
done < <(db_query "SELECT id, name, qty, min_qty FROM products ORDER BY id")

echo '</table>'

html_foot
