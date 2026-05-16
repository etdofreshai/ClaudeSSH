#!/usr/bin/env bash
set -euo pipefail

ssh-keygen -A

if [ -d /home/node/.ssh ]; then
    chown -R node:node /home/node/.ssh
    chmod 700 /home/node/.ssh
    if [ -f /home/node/.ssh/authorized_keys ]; then
        chmod 600 /home/node/.ssh/authorized_keys
    fi
fi

exec "$@"
