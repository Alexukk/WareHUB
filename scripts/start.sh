#!/bin/bash
set -e
BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
RUN_DIR="/opt/warehouse/run"

mkdir -p "$RUN_DIR"
[ -p "$RUN_DIR/events.fifo" ] || mkfifo "$RUN_DIR/events.fifo"
chmod 666 "$RUN_DIR/events.fifo"
touch "$RUN_DIR/alerts.log" "$RUN_DIR/alerts.lock"
chmod 666 "$RUN_DIR/alerts.log" "$RUN_DIR/alerts.lock"

if [ -f "$RUN_DIR/dbd.pid" ] && kill -0 "$(cat "$RUN_DIR/dbd.pid")" 2>/dev/null; then
    echo "dbd already running"
else
    nohup "$BASE_DIR/daemon/dbd.sh" >/dev/null 2>&1 &
    echo $! > "$RUN_DIR/dbd.pid"
    echo "dbd started (pid $(cat "$RUN_DIR/dbd.pid"))"
fi

if [ -f "$RUN_DIR/worker.pid" ] && kill -0 "$(cat "$RUN_DIR/worker.pid")" 2>/dev/null; then
    echo "worker already running"
else
    nohup "$BASE_DIR/scripts/worker.sh" >/dev/null 2>&1 &
    echo $! > "$RUN_DIR/worker.pid"
    echo "worker started (pid $(cat "$RUN_DIR/worker.pid"))"
fi
