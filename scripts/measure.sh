#!/bin/bash
# Launches the installed app N times on the booted simulator. Each launch does one
# reload while a native call blocks the module queue, then checks if the app is alive.
#
#   ./scripts/measure.sh [launches=10] [block_ms=12000]
set -u
launches=${1:-10}
block_ms=${2:-12000}
app=com.example.reloadcrash
crashes=0

for i in $(seq "$launches"); do
  pid=$(xcrun simctl launch --terminate-running-process booted $app \
    -runId "$(date +%s)" -blockMs "$block_ms" | awk '{print $2}')
  # 2 s before the reload, the blocking call, and time for the bundle and the invalidation.
  sleep $((block_ms / 1000 + 8))
  if kill -0 "$pid" 2>/dev/null; then
    echo "launch $i: alive"
  else
    crashes=$((crashes + 1))
    echo "launch $i: crashed"
  fi
done

xcrun simctl terminate booted $app 2>/dev/null
echo "block ${block_ms} ms: $crashes crashes in $launches launches"
