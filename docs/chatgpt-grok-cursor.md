# ChatGPT, Sora, Grok, Perplexity, Cursor, DeepSeek и Qwen через H2VPN

Веб-страницы: https://h2corp.org/vpn-dlya-chatgpt/ · https://h2corp.org/vpn-dlya-ai/

## Матрица платформ для ChatGPT и Sora

| Платформа | Клиент | Голосовой режим / UDP | Sora / OpenAI API |
| :--- | :--- | :--- | :--- |
| **iPhone / iPad (iOS)** | INCY, Karing или HAPP | Полная поддержка | Веб и приложение |
| **Android** | INCY, Karing или HAPP | Полная поддержка | Веб и приложение |
| **macOS (M1–M4 / Intel)** | INCY или Karing (TUN) | Полная поддержка | Веб, десктоп и CLI/API |
| **Windows 10 / 11** | INCY или Karing (TUN) | Полная поддержка | Веб, десктоп и CLI/API |

## Единый маршрут для остальных нейросетей

- **Grok (`grok.com` / X):** работает через ту же европейскую подписку без отдельного профиля.
- **Perplexity (`perplexity.ai`):** быстрый доступ с мобильных и десктопных устройств.
- **Cursor / GitHub Copilot:** рекомендуется **TUN-режим** в INCY или Karing на macOS / Windows / Linux.
- **DeepSeek / Qwen:** работают через автовыбор без дополнительных настроек.

## Диагностика

```bash
../scripts/check_ai_access.sh
```

Скрипт проверяет DNS и HTTPS-доступность для `chatgpt.com`, `api.openai.com`, `grok.com`, `perplexity.ai`, а также Gemini и Claude.
