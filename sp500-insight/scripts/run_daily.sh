#!/usr/bin/env bash
# run_daily.sh - run the daily scoring job and keep a dated log file.
set -euo pipefail

# Run from the sp500-insight folder, wherever the script is called from
cd "$(dirname "$0")/.."

mkdir -p logs
LOG_FILE="logs/scoring-$(date +%F).log"

# Make sure the database and backend are running
docker compose up -d db backend

{
  echo "=== Daily run started: $(date '+%F %T') ==="
  docker compose exec -T backend python -m app.scripts.run_scoring
  echo "=== Daily run finished: $(date '+%F %T') ==="
} 2>&1 | tee -a "$LOG_FILE"

# Delete logs older than 14 days
find logs -name 'scoring-*.log' -mtime +14 -delete