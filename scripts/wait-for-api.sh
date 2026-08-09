#!/usr/bin/env bash
# Ждёт готовности OpenAI-совместимого endpoint'а vLLM (/v1/models).
#
# Использование:
#   ./wait-for-api.sh [BASE_URL] [TIMEOUT_S] [INTERVAL_S]
#   BASE_URL:  по умолчанию http://localhost:8000/v1

set -euo pipefail

BASE_URL="${1:-http://localhost:8000/v1}"
TIMEOUT="${2:-900}"
INTERVAL="${3:-5}"

echo "Ожидаем ${BASE_URL}/models (таймаут ${TIMEOUT}s)..."

started="$(date +%s)"
while true; do
  if curl -sf -o /dev/null --max-time 5 "${BASE_URL}/models"; then
    echo "OK: endpoint готов"
    exit 0
  fi
  now="$(date +%s)"
  if (( now - started >= TIMEOUT )); then
    echo "Таймаут: endpoint не поднялся за ${TIMEOUT}s" >&2
    exit 1
  fi
  sleep "${INTERVAL}"
done
