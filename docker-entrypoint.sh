#!/bin/sh
set -eu

# The named Swarm volume is mounted after image creation, so its ownership
# cannot be fixed in the Dockerfile alone. Make the SQLite database writable
# before dropping privileges to the application user.
mkdir -p /data
chown -R wacalls:wacalls /data
exec su-exec wacalls /usr/local/bin/wacalls "$@"
