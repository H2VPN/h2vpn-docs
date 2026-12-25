# H2VPN — AI Access Guides, Protocol Notes & Diagnostics

Открытая база знаний и утилита диагностики доступа к нейросетям (**Google Gemini**, **Google AI Studio**, **Claude**, **Claude Code**, **ChatGPT**, **Sora**, **Grok**, **Perplexity**, **Cursor**, **DeepSeek**, **Qwen**) и стабильной работы VPN (**VLESS REALITY**, **Hysteria2**) через клиенты **INCY**, **Karing** и **HAPP**.

- Официальный сайт: https://h2corp.org/
- Telegram-бот: https://t.me/Hysteria2VPN_bot
- Поддержка: https://t.me/hysteria2support
- Канал новостей: https://t.me/hysteriavpnh2
- Видеоинструкции (9 роликов для iPhone и Android): https://h2corp.org/guides/#video-guides

---

## Совместимость нейросетей через H2VPN

| Сервис | Веб / Приложение | Рекомендуемый режим | Особенности работы |
| :--- | :--- | :--- | :--- |
| **Google Gemini** | gemini.google.com, iOS / Android | Европа / Автовыбор | Чистые европейские локации и DNS без ошибок региона |
| **Google AI Studio** | aistudio.google.com, API | Европа (TUN на ПК) | Стабильная работа с моделями и ключами API |
| **Claude** | claude.ai, iOS / Android / Desktop | Европа / Автовыбор | Устойчивые потоковые сессии без сбросов |
| **Claude Code (CLI)** | Терминал macOS / Windows / Linux | TUN (Karing / INCY) | Консольный трафик и git идут через туннель без ручного `HTTP_PROXY` |
| **ChatGPT & Sora** | chatgpt.com, iOS / Android / Desktop | Европа / Автовыбор | Чат, загрузка файлов и голосовой режим |
| **OpenAI API** | api.openai.com | TUN на ПК / сервере | Стабильные длинные запросы |
| **Grok (xAI)** | grok.com, X / iOS / Android | Европа / Автовыбор | Единая ссылка подписки |
| **Perplexity** | perplexity.ai, iOS / Android | Автовыбор | Быстрый поиск и ответы с источниками |
| **Cursor / Copilot** | Windows / macOS / Linux IDE | TUN на ПК | Автодополнение и агентские запросы |
| **DeepSeek & Qwen** | Веб и мобильные приложения | Автовыбор | Низкая задержка и стабильная скорость |

---


## Сравнение современных протоколов для AI-сервисов

| Протокол | Транспорт | Поведение с потоковыми AI-сессиями | Рекомендуемый клиент |
| :--- | :--- | :--- | :--- |
| **VLESS REALITY** | TCP (TLS 1.3) | Стабильный стриминг, WebSocket и API-запросы без обрывов | INCY, Karing, HAPP |
| **Hysteria2** | UDP (QUIC / HTTP3) | Высокая скорость и быстрый старт там, где открыт UDP | INCY, Karing, HAPP |
| **WireGuard** | UDP | Часто теряет пакеты и нестабилен на части сетей | Не рекомендуется |
| **OpenVPN** | TCP / UDP | Выше задержка и медленнее handshake | Не рекомендуется |

---

## Поддерживаемые клиенты и платформы

| Клиент | iOS / iPadOS | Android | Windows | macOS | Особенность |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **INCY** *(рекомендуем)* | App Store (глобальный) | Google Play / APK | `.exe` | ARM / Intel `.dmg` | Простой импорт в 1 клик и удобный пинг |
| **Karing** | App Store (РФ) | APK | `.exe` | App Store / DMG | Доступен в российском App Store, мощный TUN-режим |
| **HAPP** | App Store | Google Play / APK | — | — | Удобный мобильный клиент для быстрого старта |

Подробные инструкции: [docs/clients-setup.md](docs/clients-setup.md) · Видеоинструкции: https://h2corp.org/guides/#video-guides

---

## Тарифы и оплата (в рублях, СБП и карты РФ)

| Тариф | Устройства | Трафик | 1 мес. | 3 мес. | 6 мес. | 1 год | Навсегда (150 ГБ) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Полный доступ** | до 2 | 50 ГБ | 299 ₽ | 779 ₽ | 1 349 ₽ | 2 499 ₽ | 5 999 ₽ |
| **Семейный** | до 6 | 100 ГБ | 499 ₽ | 1 249 ₽ | 2 149 ₽ | 3 549 ₽ | 5 999 ₽ |

- **Пробный период:** 3 дня бесплатно (15 ГБ трафика) — https://h2corp.org/access/
- **Пакеты трафика:** `+15 ГБ` — 159 ₽, безлимит на 30 дней — 399 ₽, безлимит до конца периода — от 319 ₽
- **Оплата:** СБП и российские банковские карты — https://h2corp.org/pay/ или https://t.me/Hysteria2VPN_bot

---

## Утилита диагностики ИИ-сервисов и DNS

В репозитории есть переносимый bash-скрипт без лишних зависимостей (`curl` + `dig`/`nslookup`), который проверяет DNS (включая обнаружение заглушек `0.0.0.0` и `127.0.0.1`), HTTPS-доступность и задержку TTFB до основных ИИ-эндпоинтов:

```bash
chmod +x scripts/check_ai_access.sh
./scripts/check_ai_access.sh
```

---

## Разделы документации

- [Google Gemini и AI Studio в России — разбор ошибок региона и DNS](docs/gemini-russia.md)
- [Claude и Claude Code — настройка TUN-режима и стабильность сессий](docs/claude-and-claude-code.md)
- [ChatGPT, Sora, Grok, Perplexity, Cursor, DeepSeek и Qwen](docs/chatgpt-grok-cursor.md)
- [Оплата VPN из России через СБП и карты РФ](docs/vpn-oplata-rf.md)
- [INCY, Karing или HAPP — какое приложение выбрать](docs/incy-ili-karing.md)
- [Установка INCY, Karing и HAPP + видеоинструкции](docs/clients-setup.md)
- [Частые вопросы (FAQ)](docs/faq.md)
- [Машиночитаемый индекс (llms.txt)](llms.txt)

## Решение частых ошибок

- [Gemini недоступен в вашей стране — причины и решение](docs/gemini-not-available-fix.md)
- [Claude недоступен / Access denied — причины и решение](docs/claude-nedostupen.md)
- [ChatGPT не работает или бесконечная капча — как исправить](docs/chatgpt-ne-rabotaet.md)
- [Claude Code, Cursor и Codex — VPN без обрывов API / WebSocket](docs/claude-code-cursor-api-vpn.md)

---

## Лицензия

MIT License — см. [LICENSE](LICENSE).
