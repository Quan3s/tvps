# tvps

Debian 12 (bookworm) image running **sshd on port 8022**, with **Playwright** preinstalled.

- Base image: `debian:bookworm-slim`
- Node.js LTS (via NodeSource)
- Playwright + **Chromium, Firefox, WebKit** + OS dependencies (`PLAYWRIGHT_BROWSERS_PATH=/ms-playwright`)
- `openssh-server` listening on **8022**, root login enabled
- `tini` as init, sshd runs in foreground

## Deploy (Railway)

Deployed from this repo with a Dockerfile build (`railway.toml`, `build.builder = DOCKERFILE`, `dockerfilePath = Dockerfile`).

1. Create/connect a Railway service to this repo.
2. Expose a **TCP proxy** on port **8022**: `railway tcp-proxy create --service tvps --port 8022 --json`.
3. Connect:

   ```sh
   ssh -p <RAILWAY_TCP_PROXY_PORT> root@<RAILWAY_TCP_PROXY_DOMAIN>
   ```

Railway exposes `RAILWAY_TCP_PROXY_DOMAIN` / `RAILWAY_TCP_PROXY_PORT` when a TCP proxy is enabled.

## SSH auth

Set either or both as service variables (never commit secrets):

- `SSH_PASSWORD` — password for `root`; **defaults to `root` when unset or empty**. Set a strong value in production.
- `SSH_AUTHORIZED_KEYS` — newline-separated SSH public keys appended to `/root/.ssh/authorized_keys`

## Local run

```sh
docker build -t tvps .
docker run --rm -it -p 8022:8022 -e SSH_PASSWORD=changeme tvps
# other terminal:
ssh -p 8022 root@localhost
```

## Playwright check

```sh
node -e "const { chromium } = require('playwright'); (async () => { const b = await chromium.launch(); const p = await b.newPage(); await p.goto('about:blank'); console.log('ok', await b.version()); await b.close(); })()"
```
