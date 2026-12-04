#!/bin/bash
set -e

install -m 0644 /tmp/otserver-my.cnf /etc/mysql/conf.d/otserver.cnf

exec /usr/local/bin/docker-entrypoint.sh "$@"
