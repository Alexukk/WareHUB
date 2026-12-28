#!/bin/bash
RUN_DIR="/opt/warehouse/run"
FIFO="$RUN_DIR/events.fifo"
LOG="$RUN_DIR/alerts.log"
LOCK="$RUN_DIR/alerts.lock"

mkdir -p "$RUN_DIR"
[ -p "$FIFO" ] || mkfifo "$FIFO"
touch "$LOG" "$LOCK"

while true; do
    if IFS= read -r event < "$FIFO"; then
        [ -z "$event" ] && continue
        ts="$(date '+%F %T')"
        flock -x "$LOCK" -c "printf '%s | %s\n' '$ts' '$event' >> '$LOG'"
    fi
done
