# spark-v4flash

Деплой-артефакты для запуска **DeepSeek-V4-Flash-0731** (vLLM, TP=2)
на кластере **2x DGX Spark (Enverge Cloud)**.

Этот репозиторий — только исполняемое содержимое, которое доставляется
на кластер (`git clone` на node0). Оркестрация (Ansible-playbook'и,
запускаемые с ноутбука) и планы в репозиторий НЕ входят.

## Состав

- `vendor/` — рецепт MiaAI-Lab (см. `docs/VENDOR.md`): prebuilt-образ
  `ghcr.io/anemll/dspark-vllm-gx10:0.1.1`, docker-compose, скрипты
  start/stop/status/smoke/validate. `docker-compose.dspark.yml`
  пропатчен под Enverge (runtime nvidia + UCX-фиксы).
- `scripts/` — вспомогательные скрипты: закачка весов, wait-for-api, smoke.
- `.env.dspark.example` — шаблон конфигурации (скопировать в
  `.env.dspark` и заполнить rail IP/ifnames из `/etc/enverge/cluster.md`).

## Быстрый старт (ручной проход, Стадия 1)

На node0:

```bash
git clone https://github.com/evgenyzh/spark-v4flash.git
cd spark-v4flash
cp .env.dspark.example .env.dspark   # заполнить IP/ifnames из /etc/enverge/cluster.md
./scripts/download-weights.sh         # в tmux; ~155 GiB
# веса нужны на ОБОИХ узлах (нет общего FS) — rsync node0 -> node1
docker pull ghcr.io/anemll/dspark-vllm-gx10:0.1.1   # на обоих узлах
./vendor/start-deepseek-v4-flash-dspark.sh          # worker-first старт
./scripts/wait-for-api.sh http://localhost:8000/v1
./scripts/smoke.sh http://localhost:8000/v1
```

Ключевые параметры (`.env.dspark`): TP=2, `MAX_MODEL_LEN=1048576`
(1M контекст), `GPU_MEMORY_UTILIZATION=0.80`, KV-cache `nvfp4_ds_mla`,
DSpark (MTP_NUM_TOKENS=5), порт API 8000.

## Прочее

- Веса: `deepseek-ai/DeepSeek-V4-Flash-0731` (не gated).
- vLLM-флаги сверены с официальным рецептом
  https://recipes.vllm.ai/deepseek-ai/DeepSeek-V4-Flash .
- `--gpus all` на Enverge НЕ работает (no-cgroups sandbox) — см. патчи
  в `docs/VENDOR.md`.
