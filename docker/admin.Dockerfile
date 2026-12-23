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
# In-memory database: the app creates the schema and loads the sample data
# itself at startup (see src/lib/demo-db.ts).
CMD ["node", "scripts/next.mjs", "start"]
