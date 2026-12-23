# TelSell Demo — admin (pre-built; also sets up the database and demo data)
FROM node:22-bookworm-slim
RUN apt-get update \
  && apt-get install -y --no-install-recommends openssl ca-certificates \
  && rm -rf /var/lib/apt/lists/*
ENV COREPACK_ENABLE_DOWNLOAD_PROMPT=0 \
    NEXT_TELEMETRY_DISABLED=1
WORKDIR /app

COPY admin/ ./
RUN corepack pnpm install --frozen-lockfile

ENV NODE_ENV=production HOST=0.0.0.0
EXPOSE 3101
# Tables, then demo data (skipped when already there), then the app
CMD ["sh", "-c", "corepack pnpm exec prisma migrate deploy && node prisma/seed.cjs && exec node scripts/next.mjs start"]
