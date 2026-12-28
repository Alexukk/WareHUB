#!/bin/bash
set -e
BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$BASE_DIR"

sudo mkdir -p /opt/warehouse/lib /opt/warehouse/run
sudo chown "$USER" /opt/warehouse/run

sudo cp -r www/* /var/www/html/
if ls lib/*.sh >/dev/null 2>&1; then
    sudo cp lib/*.sh /opt/warehouse/lib/
fi
if ls cgi-bin/*.sh >/dev/null 2>&1; then
    sudo cp cgi-bin/*.sh /usr/lib/cgi-bin/
    sudo chmod 755 /usr/lib/cgi-bin/*.sh
fi

echo "deployed"
