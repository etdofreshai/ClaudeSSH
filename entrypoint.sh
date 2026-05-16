#!/usr/bin/env bash
set -euo pipefail

ssh-keygen -A

# Ensure /home/node exists and is owned by node (volume mounts may reset perms)
if [ ! -d /home/node ]; then
    mkdir -p /home/node
fi
chown node:node /home/node
chmod 755 /home/node

install -d -m 0700 -o node -g node /home/node/.ssh

if [ -n "${SSH_PUBLIC_KEY:-}" ]; then
    echo "$SSH_PUBLIC_KEY" > /home/node/.ssh/authorized_keys
fi

if [ -f /home/node/.ssh/authorized_keys ]; then
    chmod 600 /home/node/.ssh/authorized_keys
    chown node:node /home/node/.ssh/authorized_keys
fi

if [ -n "${NODE_PASSWORD:-}" ]; then
    echo "node:$NODE_PASSWORD" | chpasswd
else
    passwd -l node || true
fi

exec "$@"
