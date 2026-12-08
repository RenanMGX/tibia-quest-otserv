#!/bin/sh
set -e

(
  while true; do
    python3 -u /usr/local/bin/ws_proxy.py || true
    sleep 1
  done
) &
exec nginx -g "daemon off;"
