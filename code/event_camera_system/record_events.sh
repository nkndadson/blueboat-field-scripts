#!/usr/bin/env bash
set -e

OUT_DIR="$HOME/evcamera/recordings"
DURATION="${1:-}"

mkdir -p "$OUT_DIR"
OUT_FILE="$OUT_DIR/record_$(date +%Y%m%d_%H%M%S).raw"

if [ -n "$DURATION" ]; then
    echo "Recording for ${DURATION}s"
    python3 "$HOME/evcamera/record_events.py" -o "$OUT_FILE" -d "$DURATION"
else
    echo "Recording until stopped"
    python3 "$HOME/evcamera/record_events.py" -o "$OUT_FILE"
fi

echo "Saved: $OUT_FILE"