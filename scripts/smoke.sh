#!/usr/bin/env bash
# Smoke-тест OpenAI-совместимого endpoint'а vLLM (DeepSeek-V4-Flash-0731).
#
# Использование:
#   ./smoke.sh [BASE_URL] [MODEL]
#   BASE_URL: http://localhost:8000/v1 (по умолчанию)
#   MODEL:    deepseek-v4-flash-0731 (по умолчанию)
#
# Проверяет: /v1/models, простой chat, chat с tool call.
# Выводит первые ~1500 символов каждого ответа.

set -euo pipefail

BASE_URL="${1:-http://localhost:8000/v1}"
MODEL="${2:-deepseek-v4-flash-0731}"

say() { echo; echo "=== $* ==="; }

say "GET /v1/models"
curl -sf --max-time 30 "${BASE_URL}/models" \
  | python3 -c "import json,sys; d=json.load(sys.stdin); [print(' model:', m['id'], '| max_model_len:', m.get('max_model_len')) for m in d['data']]"

say "POST /v1/chat/completions (простой промпт)"
curl -sf --max-time 600 "${BASE_URL}/chat/completions" \
  -H "Content-Type: application/json" \
  -d "{
    \"model\": \"${MODEL}\",
    \"messages\": [{\"role\": \"user\", \"content\": \"Напиши одно слово: ок\"}],
    \"max_tokens\": 64,
    \"temperature\": 0
  }" \
  | python3 -c "
import json,sys
d=json.load(sys.stdin)
msg=d['choices'][0]['message']
print(' content:', repr((msg.get('content') or '')[:500]))
if msg.get('reasoning_content'):
    print(' reasoning:', repr((msg['reasoning_content'] or '')[:300]))
print(' usage:', d.get('usage'))
"

say "POST /v1/chat/completions (tool call)"
curl -sf --max-time 600 "${BASE_URL}/chat/completions" \
  -H "Content-Type: application/json" \
  -d "{
    \"model\": \"${MODEL}\",
    \"messages\": [{\"role\": \"user\", \"content\": \"Сколько будет 17*19? Верни число через вызов инструмента calc.\"}],
    \"tools\": [{
      \"type\": \"function\",
      \"function\": {
        \"name\": \"calc\",
        \"description\": \"Вычисление арифметики\",
        \"parameters\": {
          \"type\": \"object\",
          \"properties\": {\"expr\": {\"type\": \"string\", \"description\": \"Выражение\"}},
          \"required\": [\"expr\"]
        }
      }
    }],
    \"tool_choice\": \"auto\",
    \"max_tokens\": 256,
    \"temperature\": 0
  }" \
  | python3 -c "
import json,sys
d=json.load(sys.stdin)
msg=d['choices'][0]['message']
print(' content:', repr((msg.get('content') or '')[:500]))
if msg.get('tool_calls'):
    for tc in msg['tool_calls']:
        print(' tool_call:', tc.get('type'), '|', tc['function'].get('name'), '|', repr((tc['function'].get('arguments') or '')[:300]))
else:
    print(' tool_calls: НЕТ — модель не вызвала инструмент')
"

echo
echo "Smoke завершён."
