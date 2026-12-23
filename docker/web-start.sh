#!/bin/sh
# Start the website, then load the catalog once so the first visitor sees the
# plans (the image was built before the admin and its data existed).
node scripts/next.mjs start &
pid=$!
trap 'kill -TERM $pid; wait $pid' TERM INT

i=0
until curl -s -o /dev/null "http://127.0.0.1:${PORT:-3100}/"; do
  i=$((i + 1))
  [ $i -gt 60 ] && break
  sleep 1
done
curl -s -o /dev/null -X POST -H "Authorization: Bearer $INTERNAL_API_KEY" \
  "http://127.0.0.1:${PORT:-3100}/api/revalidate"
for p in /zh /en /zh/mobile /en/mobile /zh/deals /en/deals; do
  curl -s -o /dev/null "http://127.0.0.1:${PORT:-3100}$p"
done

wait $pid
