#!/usr/bin/env bash
set -euo pipefail

PORT="${1:-7979}"
CLI="${DESIGNCRAFT_CLI:-/Applications/DesignCraft.app/Contents/MacOS/designcraft-cli}"
APP="${DESIGNCRAFT_APP:-/Applications/DesignCraft.app/Contents/MacOS/DesignCraft}"

if "$CLI" app --port "$PORT" file.presets >/dev/null 2>&1; then
  echo "DesignCraft is already listening on 127.0.0.1:$PORT"
  exit 0
fi

echo "Launching DesignCraft with --control $PORT..."
nohup "$APP" --control "$PORT" >/tmp/designcraft-control.log 2>&1 &
disown

for _ in $(seq 1 30); do
  if "$CLI" app --port "$PORT" file.presets >/dev/null 2>&1; then
    echo "DesignCraft is ready on 127.0.0.1:$PORT"
    exit 0
  fi
  sleep 0.5
done

echo "DesignCraft started, but port $PORT did not respond within 15s. Check /tmp/designcraft-control.log" >&2
exit 1
