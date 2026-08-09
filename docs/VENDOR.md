# Vendor: MiaAI-Lab/DeepSeek-v4-Flash-DSpark-2x-DGX-Spark

Поддерево `vendor/` — полная копия upstream-репозитория (без `.git`),
проверенного рецепта для 2x DGX Spark (TP=2, DSpark, 1M контекст).

- Upstream: https://github.com/MiaAI-Lab/DeepSeek-v4-Flash-DSpark-2x-DGX-Spark
- Pinned commit: `a4ce87a2f47f1be8fe64c297a0cf33a9a5e509aa`
- Лицензия/attribution: см. `vendor/CREDITS.md` и `vendor/LICENSE`.

## Локальные патчи относительно upstream (только docker-compose.dspark.yml)

1. **Enverge GPU-доступ**: `gpus: all` заменён на `runtime: nvidia` +
   `NVIDIA_VISIBLE_DEVICES: all`. Инстанс Enverge — unprivileged sandbox,
   NVIDIA runtime работает в no-cgroups режиме; флаг `--gpus all` там
   не работает (см. https://app.enverge.ai/docs/).

2. **UCX-фиксы утечки памяти** (multi-node TP=2): в `environment`
   контейнера добавлены
   - `UCX_MEM_MMAP_HOOK_MODE: none`
   - `UCX_RCACHE_MAX_UNRELEASED: 1024`

   Без них UCX-кэш регистрации памяти растёт неограниченно (~14 MB на
   запрос) и на GB10 (unified memory) доводит хост до OOM-фриза под
   нагрузкой. Источник: форумный гайд GanyX19 (DGX Spark / GB10).

## Как обновить vendor

1. Подтянуть upstream, заново применить патчи из этого файла.
2. Обновить pinned commit в этом файле.

## Прочее (без патчей)

- `vendor/.env.dspark.example` — upstream-шаблон; НАШ шаблон под Enverge
  лежит в корне репозитория (`.env.dspark.example`) и перекрывает его
  по назначению.
- Stage-C overlay / `build-dspark-vllm-runtime.sh` — не используются
  (работаем на prebuilt `ghcr.io/anemll/dspark-vllm-gx10:0.1.1`).
