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

FIFO="/opt/warehouse/run/events.fifo"

if [ "$type" = "in" ]; then
    out="$(db_query "UPDATE products SET qty = qty + $qty WHERE id = $id; SELECT ROW_COUNT();")"
    if [[ $out == ERROR* ]]; then
        echo "<p>$(printf '%s' "$out" | html_escape)</p>"
    elif [ "$out" = "1" ]; then
        echo "<p>RESULT: OK (id=$id, +$qty)</p>"
    else
        echo "<p>RESULT: NOT_FOUND (id=$id)</p>"
    fi
else
    out="$(db_query "UPDATE products SET qty = qty - $qty WHERE id = $id AND qty >= $qty; SELECT ROW_COUNT();")"
    if [[ $out == ERROR* ]]; then
        echo "<p>$(printf '%s' "$out" | html_escape)</p>"
    elif [ "$out" = "1" ]; then
        echo "<p>RESULT: OK (id=$id, -$qty)</p>"
        row="$(db_query "SELECT name, qty, min_qty FROM products WHERE id = $id;")"
        IFS=$'\t' read -r p_name p_qty p_min <<< "$row"
        if [ -n "$p_qty" ] && [ "$p_qty" -lt "$p_min" ] 2>/dev/null; then
            if [ -p "$FIFO" ]; then
                timeout 1 bash -c "printf 'LOW_STOCK id=%s name=%s qty=%s min=%s\n' '$id' '$p_name' '$p_qty' '$p_min' > '$FIFO'" 2>/dev/null || true
            fi
        fi
    else
        echo "<p>RESULT: NOT_ENOUGH (id=$id, requested=$qty)</p>"
    fi
fi

echo '<p><a href="/cgi-bin/list.sh">Back to Inventory</a></p>'
html_foot
