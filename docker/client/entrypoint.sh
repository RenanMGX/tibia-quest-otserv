#!/bin/sh
set -e

python3 /usr/local/bin/ws_proxy.py &
exec nginx -g "daemon off;"
