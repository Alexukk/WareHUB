#!/bin/bash
IFS= read -r query || exit 0
[ -z "$query" ] && exit 0

case "$query" in
    SELECT*|INSERT*|UPDATE*|DELETE*)
        mysql --defaults-extra-file=/opt/warehouse/db.cnf -N -B -e "$query" 2>&1 < /dev/null
        ;;
    *)
        echo "ERROR: not allowed"
        ;;
esac
