# Gemini недоступен в вашей стране — почему ошибка появляется даже с VPN и как исправить

Even when a standard VPN is connected, Google Gemini (`gemini.google.com`) and AI Studio (`aistudio.google.com`) often return:
- `Gemini isn't available in your country`
- `HTTP 403` / `HTTP 451`
- Infinite reload loops or repeated verification prompts.

## Диагностика по симптомам

| Симптом | Вероятная причина | Что проверять вручную |
| --- | --- | --- |
| «Gemini isn't available in your country» | IP-адрес датацентра помечен Google как РФ или прокси/VPN | Проверить геолокацию/ASN выхода, менять подсети/VPS |
| Обычные сайты открываются, а Gemini возвращает 403/451 | Утечка DNS провайдера или HTTP/3 (QUIC) в обход туннеля | Отключить сторонний DoH, проверить системный resolver, закрыть обходной UDP/443 |
| В инкогнито работает, в приложении — нет | Кэш региона Google-аккаунта, старые cookie, App Store / Play Store | Очистить кэш, перезапустить приложение, проверить страну профиля оплаты |
| Медленный ответ или сброс на мобильной сети | Перегруженный узел или DPI на UDP/TLS | Перейти с WireGuard/OpenVPN на VLESS REALITY или Hysteria2 |

## Ручной способ исправления

1. **Подобрать чистый европейский IP** (не из массовых перепроданных диапазонов датацентров).
2. **Настроить современный транспорт** (VLESS REALITY или Hysteria2 вместо обычного WireGuard/OpenVPN).
3. **Убрать утечки DNS и IPv6** для `google.com`, `googleapis.com` и `ai.google.dev`.
4. **Проверить в окне инкогнито** и полностью перезапустить мобильное приложение Gemini.

С помощью скрипта в этом репозитории можно быстро проверить доступность хостов:

```bash
bash scripts/check_ai_access.sh
```

## Готовое решение без настройки VPS

Если не хочется тратить вечер на аренду сервера, подбор чистых IP и ручную настройку DNS/маршрутов — в **H2VPN** (`https://h2corp.org`, Telegram-бот `@Hysteria2VPN_bot`) чистые европейские локации и профили под **INCY / Karing / HAPP** уже настроены из коробки:
- Бесплатный тест: **3 дня** без привязки карты (`https://h2corp.org/access/`).
- Тариф: от **299 ₽/мес** (СБП и карты РФ).
- Разбор на сайте: `https://h2corp.org/gemini-nedostupen/`
