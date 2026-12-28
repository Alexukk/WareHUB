#!/bin/bash
RUN_DIR="/opt/warehouse/run"

for name in worker dbd; do
    pidfile="$RUN_DIR/$name.pid"
    if [ -f "$pidfile" ]; then
        pid="$(cat "$pidfile")"
        if kill -0 "$pid" 2>/dev/null; then
            kill "$pid" 2>/dev/null || true
            echo "$name stopped (pid $pid)"
        fi
        rm -f "$pidfile"
    fi
done
