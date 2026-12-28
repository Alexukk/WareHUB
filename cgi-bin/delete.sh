#!/bin/bash
set -f
source /opt/warehouse/lib/common.sh

html_head "Delete Product Result"

id="$(get_param id)"
re_num='^[0-9]{1,9}$'

if [[ ! $id =~ $re_num ]]; then
    echo "<p>ERROR: invalid id</p>"
    html_foot
    exit 0
fi

out="$(db_query "DELETE FROM products WHERE id = $id; SELECT ROW_COUNT();")"
if [[ $out == ERROR* ]]; then
    echo "<p>$(printf '%s' "$out" | html_escape)</p>"
elif [ "$out" = "1" ]; then
    echo "<p>RESULT: OK — deleted product id=$id</p>"
else
    echo "<p>RESULT: NOT_FOUND (id=$id)</p>"
fi

echo '<p><a href="/cgi-bin/list.sh">Back to Inventory</a></p>'
html_foot
