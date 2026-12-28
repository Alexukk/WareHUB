#!/bin/bash

html_escape() {
    sed -e 's/&/\&amp;/g' \
        -e 's/</\&lt;/g' \
        -e 's/>/\&gt;/g' \
        -e 's/"/\&quot;/g'
}

html_head() {
    local title="$1"
    printf 'Content-type: text/html; charset=utf-8\r\n\r\n'
    cat << HTML
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>WareHub — $(printf '%s' "$title" | html_escape)</title>
</head>
<body>
  <nav>
    <a href="/">Home</a> |
    <a href="/about.html">About</a> |
    <a href="/cgi-bin/list.sh">Inventory</a> |
    <a href="/add.html">Add Product</a> |
    <a href="/move.html">Stock In / Out</a> |
    <a href="/cgi-bin/alerts.sh">Alerts</a> |
    <a href="/cgi-bin/status.sh">Status</a>
  </nav>
  <hr>
  <h1>$(printf '%s' "$title" | html_escape)</h1>
HTML
}

html_foot() {
    cat << 'HTML'
</body>
</html>
HTML
}

# Temporary direct DB access (will be replaced with socket daemon in Step 6)
db_query() {
    mysql --defaults-extra-file=/opt/warehouse/db.cnf -N -B -e "$1" 2>&1
}

urldecode() {
    local s="${1//+/ }"
    printf '%b' "${s//%/\\x}"
}

get_param() {
    local key="$1"
    local pair
    local IFS='&'
    for pair in $QUERY_STRING; do
        if [ "${pair%%=*}" = "$key" ]; then
            urldecode "${pair#*=}"
            return
        fi
    done
}
