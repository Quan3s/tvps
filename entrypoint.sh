#!/usr/bin/env bash
set -euo pipefail

# Optional root password: set SSH_PASSWORD env (e.g. Railway service variable).
if [[ -n "${SSH_PASSWORD:-}" ]]; then
  printf 'root:%s\n' "$SSH_PASSWORD" | chpasswd
fi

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
