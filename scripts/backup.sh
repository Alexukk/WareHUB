#!/bin/bash
BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BACKUP_DIR="$HOME/backups"
mkdir -p "$BACKUP_DIR"

STAMP="$(date +%F_%H%M)"
ARCHIVE="$BACKUP_DIR/warehouse_${STAMP}.tar.gz"

if tar czf "$ARCHIVE" -C "$(dirname "$BASE_DIR")" "$(basename "$BASE_DIR")"; then
    echo "OK: $ARCHIVE"
    ls -t "$BACKUP_DIR"/warehouse_*.tar.gz | tail -n +6 | xargs -r rm
else
    echo "FAILED"
    exit 1
fi
