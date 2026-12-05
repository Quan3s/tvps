# syntax=docker/dockerfile:1
# Debian 12 (bookworm) + Playwright (Chromium/Firefox/WebKit) + openssh-server (port 8022)
FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive \
    PLAYWRIGHT_BROWSERS_PATH=/ms-playwright \
    NODE_ENV=production

# System packages + Node.js LTS + openssh-server
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        gnupg \
        git \
        openssh-server \
        sudo \
        tini \
        xz-utils \
    && mkdir -p /etc/apt/keyrings \
    && curl -fsSL https://deb.nodesource.com/setup_22.x | bash - \
    && apt-get install -y --no-install-recommends nodejs \
    && rm -rf /var/lib/apt/lists/*

# Playwright + browser system dependencies + browser binaries
RUN npm install -g playwright \
    && npx playwright install --with-deps chromium firefox webkit \
    && chmod -R a+rX "$PLAYWRIGHT_BROWSERS_PATH" \
    && npm cache clean --force

# sshd: host keys + privilege-separation dir
RUN mkdir -p /run/sshd /root/.ssh \
    && chmod 700 /root/.ssh \
    && ssh-keygen -A

COPY sshd_config /etc/ssh/sshd_config
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 8022

# SSH_AUTHORIZED_KEYS (newline-separated public keys) and SSH_PASSWORD (root password; default "root")
# can be provided as environment variables / Railway service variables.

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/entrypoint.sh"]
