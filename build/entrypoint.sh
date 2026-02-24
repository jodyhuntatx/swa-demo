#!/bin/bash
# from: https://github.com/devdotnetorg/docker-openssh-server
echo "Start entrypoint.sh"

set -ex

# Folder for sshd. No Change.
mkdir -p /var/run/sshd

# Key generation
ls /etc/ssh/ssh_host_* >/dev/null 2>&1 && echo "Keys found" || echo "Key generation." && ssh-keygen -A

echo "Run sshd"

exec "$@"
