#!/usr/bin/env bash
# Закачка весов DeepSeek-V4-Flash-0731 с Hugging Face.
# Запускать на node0 (в tmux пользователем). ~155 GiB, 48 safetensors.
#
# Использование:
#   ./download-weights.sh           # напечатать команду (по умолчанию)
#   ./download-weights.sh --run     # выполнить в фоне (nohup) с логом
#   ./download-weights.sh --progress # текущий размер HF-кэша (du -sh)

set -euo pipefail

MODEL="${DSPARK_MODEL:-deepseek-ai/DeepSeek-V4-Flash-0731}"
HF_CACHE="${HF_CACHE:-${HOME}/.cache/huggingface}"
LOG_DIR="${HOME}/.cache/dspark-tmp"

case "${1:-}" in
  --run)
    mkdir -p "${LOG_DIR}"
    HF_HUB_ENABLE_HF_TRANSFER=1 nohup huggingface-cli download "${MODEL}" \
      > "${LOG_DIR}/weights-download.log" 2>&1 &
    echo "Закачка запущена: PID $! | лог: ${LOG_DIR}/weights-download.log"
    echo "Следить: tail -f ${LOG_DIR}/weights-download.log"
    ;;
  --progress)
    du -sh "${HF_CACHE}" 2>/dev/null || echo "HF-кэш пока пуст: ${HF_CACHE}"
    ;;
  --help|-h)
    echo "Использование: $(basename "$0") [--run|--progress]"
    ;;
  *)
    cat <<EOF
Команда для tmux на node0 (БЕЗ --local-dir — нужен стандартный hub layout,
compose ищет encoding/encoding_dsv4.py в ~/.cache/huggingface/hub/...):

  HF_HUB_ENABLE_HF_TRANSFER=1 huggingface-cli download ${MODEL}

Токен не нужен (репозиторий не gated).
Варианты: $(basename "$0") --run | --progress
EOF
    ;;
esac
