# TelSell Demo — public website (pre-built)
FROM node:22-bookworm-slim
RUN apt-get update \
  && apt-get install -y --no-install-recommends curl ca-certificates \
  && rm -rf /var/lib/apt/lists/*
ENV COREPACK_ENABLE_DOWNLOAD_PROMPT=0 \
    NEXT_TELEMETRY_DISABLED=1
WORKDIR /app

COPY web/ ./
RUN corepack pnpm install --frozen-lockfile

COPY docker/web-start.sh /usr/local/bin/web-start
RUN chmod +x /usr/local/bin/web-start
ENV NODE_ENV=production HOST=0.0.0.0
EXPOSE 3100
CMD ["web-start"]
