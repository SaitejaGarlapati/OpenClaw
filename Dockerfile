# syntax=docker/dockerfile:1.7

FROM node:22-bookworm-slim

ARG OPENCLAW_REPO="https://github.com/openclaw/openclaw.git"
ARG OPENCLAW_REF="v2026.2.24"

ENV DEBIAN_FRONTEND=noninteractive \
    NODE_ENV=production \
    HOME=/home/node \
    OPENCLAW_HOME=/home/node/.openclaw \
    OPENCLAW_WORKSPACE=/workspace \
    XDG_CACHE_HOME=/home/node/.cache \
    COREPACK_HOME=/home/node/.cache/node/corepack \
    PLAYWRIGHT_BROWSERS_PATH=/home/node/.cache/ms-playwright

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    git \
    gnupg \
    tini \
    bash \
    jq \
 && rm -rf /var/lib/apt/lists/*

# Docker CLI only, so OpenClaw can manage sandbox containers via docker.sock
RUN install -m 0755 -d /etc/apt/keyrings \
 && curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg \
 && chmod a+r /etc/apt/keyrings/docker.gpg \
 && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian bookworm stable" > /etc/apt/sources.list.d/docker.list \
 && apt-get update \
 && apt-get install -y --no-install-recommends docker-ce-cli docker-compose-plugin \
 && rm -rf /var/lib/apt/lists/*

RUN corepack enable

RUN git clone --depth=1 --branch "${OPENCLAW_REF}" "${OPENCLAW_REPO}" /app

RUN mkdir -p \
    /home/node/.openclaw \
    /workspace \
    /home/node/.cache/node/corepack \
    /home/node/.cache/ms-playwright \
 && chown -R node:node /home/node /workspace /app

RUN pnpm install --frozen-lockfile \
 && pnpm build \
 && pnpm ui:build \
 && test -f /app/dist/entry.js -o -f /app/dist/entry.mjs

USER node

ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["/bin/bash", "-lc", "cp /config/openclaw.json ${OPENCLAW_HOME}/openclaw.json && exec node /app/openclaw.mjs gateway run --port 18789"]