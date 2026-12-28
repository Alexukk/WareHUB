#!/bin/bash
set -e

echo "=== 1. Services & Listening Ports ==="
ss -tlnp | grep -E "(:80|:7000)" || true

echo ""
echo "=== 2. Socket Daemon & Credential Isolation ==="
echo "SELECT 1:"
echo "SELECT 1" | ncat 127.0.0.1 7000
echo "DROP TABLE products:"
echo "DROP TABLE products" | ncat 127.0.0.1 7000
echo "Apache reading db.cnf:"
sudo -u www-data cat /opt/warehouse/db.cnf 2>&1 || true

echo ""
echo "=== 3. SQL Injection Whitelist Check ==="
curl -s "http://localhost/cgi-bin/add.sh?name=x%27%3B+DROP+TABLE+products%3B+--&qty=1&min_qty=0" | grep -o "ERROR:[^<]*"

echo ""
echo "=== 4. Atomic Concurrency Test (20 parallel OUT requests, qty=10) ==="
sudo mysql warehouse -e "UPDATE products SET qty=10 WHERE id=1;"
for i in $(seq 1 20); do
    curl -s "http://localhost/cgi-bin/move.sh?id=1&qty=1&type=out" | grep -o 'RESULT: [A-Z_]*' &
done | sort | uniq -c
echo "Final qty in DB:"
sudo mysql warehouse -N -e "SELECT qty FROM products WHERE id=1;"

echo ""
echo "=== 5. Async FIFO Alert Log (last 5 lines) ==="
tail -n 5 /opt/warehouse/run/alerts.log
