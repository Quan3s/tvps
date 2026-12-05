#!/usr/bin/env bash
set -euo pipefail

# Root password: SSH_PASSWORD env (e.g. Railway service variable), default "root".
# WARNING: default "root" is insecure; set SSH_PASSWORD or SSH_AUTHORIZED_KEYS in production.
printf 'root:%s\n' "${SSH_PASSWORD:-root}" | chpasswd

# Optional authorized public keys: SSH_AUTHORIZED_KEYS, newline-separated.
if [[ -n "${SSH_AUTHORIZED_KEYS:-}" ]]; then
  mkdir -p /root/.ssh
  chmod 700 /root/.ssh
  printf '%s\n' "$SSH_AUTHORIZED_KEYS" >> /root/.ssh/authorized_keys
  sort -u /root/.ssh/authorized_keys -o /root/.ssh/authorized_keys
  chmod 600 /root/.ssh/authorized_keys
fi

mkdir -p /run/sshd
ssh-keygen -A

exec /usr/sbin/sshd -D -e
