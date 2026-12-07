#!/usr/bin/env bash
# setup.sh - start the S&P 500 Insight stack and prepare the database.
# Safe to run repeatedly: migrations and the universe seed are idempotent.
set -euo pipefail

# Always run from the sp500-insight folder, wherever the script is called from
cd "$(dirname "$0")/.."

echo "==> Checking Docker..."
if ! command -v docker >/dev/null 2>&1; then
  echo "ERROR: docker is not installed or not on PATH." >&2
  exit 1
fi

echo "==> Checking .env..."
if [ ! -f .env ]; then
  echo "ERROR: .env not found. Create it with FMP_API_KEY and TIINGO_API_KEY." >&2
  exit 1
fi

echo "==> Starting services..."
make up

echo "==> Waiting for the database to be healthy..."
status="starting"
for _ in $(seq 1 30); do
  status=$(docker inspect --format '{{.State.Health.Status}}' sp500-db 2>/dev/null || echo "starting")
  if [ "$status" = "healthy" ]; then
    break
  fi
  sleep 2
done

if [ "$status" != "healthy" ]; then
  echo "ERROR: database did not become healthy within 60 seconds." >&2
  exit 1
fi

echo "==> Running migrations..."
make migrate

echo "==> Seeding the S&P 500 universe..."
make seed-universe

echo "==> Done. API docs: http://localhost:8000/docs"