#!/bin/bash
set -f
source /opt/warehouse/lib/common.sh

html_head "Stock Movement Result"

id="$(get_param id)"
qty="$(get_param qty)"
type="$(get_param type)"

re_num='^[0-9]{1,9}$'

if [[ ! $id =~ $re_num ]] || [[ ! $qty =~ $re_num ]] || [ "$qty" -lt 1 ]; then
    echo "<p>ERROR: invalid id or qty (qty must be &gt;= 1)</p>"
    html_foot
    exit 0
fi

if [ "$type" != "in" ] && [ "$type" != "out" ]; then
    echo "<p>ERROR: invalid type (must be 'in' or 'out')</p>"
    html_foot
    exit 0
fi

# Naive version (Step 5): read -> check -> write (vulnerable to race condition, fixed in Step 7)
current="$(db_query "SELECT qty FROM products WHERE id = $id;")"
if [[ $current == ERROR* ]]; then
    echo "<p>$(printf '%s' "$current" | html_escape)</p>"
    html_foot
    exit 0
fi

if [ -z "$current" ]; then
    echo "<p>RESULT: NOT_FOUND</p>"
    html_foot
    exit 0
fi

if [ "$type" = "in" ]; then
    new_qty=$((current + qty))
    out="$(db_query "UPDATE products SET qty = $new_qty WHERE id = $id;")"
    if [[ $out == ERROR* ]]; then
        echo "<p>$(printf '%s' "$out" | html_escape)</p>"
    else
        echo "<p>RESULT: OK (id=$id, $current -&gt; $new_qty)</p>"
    fi
else
    if [ "$current" -lt "$qty" ]; then
        echo "<p>RESULT: NOT_ENOUGH (available=$current, requested=$qty)</p>"
    else
        new_qty=$((current - qty))
        out="$(db_query "UPDATE products SET qty = $new_qty WHERE id = $id;")"
        if [[ $out == ERROR* ]]; then
            echo "<p>$(printf '%s' "$out" | html_escape)</p>"
        else
            echo "<p>RESULT: OK (id=$id, $current -&gt; $new_qty)</p>"
        fi
    fi
fi

echo '<p><a href="/cgi-bin/list.sh">Back to Inventory</a></p>'
html_foot
