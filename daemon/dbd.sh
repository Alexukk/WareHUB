#!/bin/bash
BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
exec ncat -l -k 127.0.0.1 7000 --sh-exec "$BASE_DIR/daemon/handler.sh"
