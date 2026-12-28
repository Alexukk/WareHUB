#!/bin/bash
set -f
source /opt/warehouse/lib/common.sh

html_head "Add Product Result"

name="$(get_param name)"
qty="$(get_param qty)"
min_qty="$(get_param min_qty)"

re_name='^[A-Za-z0-9 ._-]{1,100}$'
re_num='^[0-9]{1,9}$'

if [[ ! $name =~ $re_name ]]; then
    echo "<p>ERROR: invalid product name (allowed: letters, digits, space, . _ -)</p>"
    html_foot
    exit 0
fi

if [[ ! $qty =~ $re_num ]] || [[ ! $min_qty =~ $re_num ]]; then
    echo "<p>ERROR: quantity and min_qty must be non-negative integers</p>"
    html_foot
    exit 0
fi

out="$(db_query "INSERT INTO products (name, qty, min_qty) VALUES ('$name', $qty, $min_qty);")"
if [[ $out == ERROR* ]]; then
    echo "<p>$(printf '%s' "$out" | html_escape)</p>"
else
    echo "<p>RESULT: OK — added <strong>$(printf '%s' "$name" | html_escape)</strong> (qty=$qty, min_qty=$min_qty)</p>"
fi

echo '<p><a href="/cgi-bin/list.sh">Back to Inventory</a></p>'
html_foot
