# Visual regression — 2026-12-15 (тик 8)

Метод: BrowserOS neo (Chromium-профиль владельца) ×2 захода + curl-истина с сервера
(без кэша). Скриншоты просмотрены агентом inline; PNG в репозиторий не складываем —
браузер профиля отдаёт старую сборку из SW-кэша (см. «Кэш» ниже), скриншот нового
билда в этом профиле получить не удалось, что честно зафиксировано вместо подделки.

## Роут: https://good-time-agency-130-17-9-230.sslip.io/

- Загрузка: прелоадер «Загрузка N%» — на 2,5 с был виден **328%** (баг формулы:
  `received` в декомпрессированных байтах делится на compressed Content-Length).
  Исправлено в этом тике: показ ограничен 99% до стадии компиляции.
- Через ~12 с приложение рендерит home целиком (вне Telegram initData): шапка
  GOOD TIME AGENCY, 5 карточек (Квесты/Календарь/Секретные/Брони/Агентство),
  партнёрская строка AvocadoVPN, блок «📅 Ближайшие события» с пустым состоянием
  «Анонсы скоро появятся — следите за календарём», кнопка связи, bottom-nav.
- Title документа: «Good Time Agency».

## Кэш / SW (главная аномалия тика)

- Сервер (curl, без кэша): index ссылается на wasm `de5d3dc4…` → после этого тика
  `e0976822…`; в байтах wasm есть `uikit-support-btn`/`uikit-events-empty`,
  старого инлайн-зелёного `#16a34a` у кнопки нет (0 совпадений).
- Профиль BrowserOS: после деплоев fb47064/d49cc24 продолжал грузить wasm
  `9c8c911c…` (снятие SW, caches.delete, CDP clearDataForOrigin не помогли в этом
  профиле) — рендерил старый home с зелёной кнопкой без классов.
- Корень: `index.html` отдавался без Cache-Control, а SW `woody-pwa-v2`
  прекэшировал `/` и `/index.html` и не бампался. Фикс (#22): SW → `woody-pwa-v3`
  + fetch `cache:'no-store'` для навигаций и precache; Caddy: `no-store` для
  `/`, `/index.html`, `/sw.js` (reload через admin API: `caddy reload --force`,
  systemd ExecReload падает на namespace). Заголовки подтверждены curl'ом.
- Для живых юзеров в Telegram WebView тот же механизм обновления SW должен
  подхватить v3 при ближайших навигациях; полный рестарт MiniApp (урок №7 AGENTS.md)
  по-прежнему обязателен после деплоя фронта.

## Ограничения проверки

- Полноценный home с персональными данными требует Telegram initData; в голом
  браузере виден только публичный shell и пустое состояние событий.
- Скриншот нового events-блока в браузере не получен (SW-кэш профиля) — вместо
  него: curl-доказательство классов в wasm + computed-стили из CSS-ассета
  (`ops/check-uikit.sh <url>` зелёный). Следующий шаг: подписанный initData-харнесс
  через CDP addScriptToEvaluateOnNewDocument (тик 9 кандидат).

## Тик 9: signed-initData harness — попытка и ограничение среды

- Минтер готов и работает: `ops/mint-test-initdata.py` на сервере выпускает
  валидный initData для тестового uid ≥999000000 (токен не печатается).
- BrowserOS: `Page.addScriptToEvaluateOnNewDocument` с моком Telegram не дал
  эффекта (tgUser остался null; настоящий `telegram-web-app.js` перекрывает
  `window.Telegram`, а polling-подмена в том же скрипте не сработала — CDP-домен
  Page в neo-sandbox, видимо, ограничен). SW-кэш профиля при этом по-прежнему
  отдавал старый wasm `9c8c911c…`; серверная правда — новый `e0976822…` (curl).
- Следующий кандидат (тик 10): локальная копия dist с мок-скриптом, вставленным
  в index.html ДО telegram-web-app.js, раздача через python http.server и
  открытие localhost в neo — инъекция детерминированная, без CDP.

## Тик 12: checkout закрыт намеренно; роут квестов визуально цел

- Прямой заход на `/checkout` рендерит home: по коду роут закрыт для юзеров
  (`src/ui/routes.rs` Checkout → `AgencyHomeScreen`, «legacy product route is
  closed for users») — это продуктовое решение (покупка в диалогах бота), не баг.
  Визуальная QA checkout-экрана поэтому N/A; компонент экрана ещё компилируется,
  но не монтируется роутом.
- Вместо него проверен роут квестов (клик по карточке I): заголовок, 3 карточки
  с фото/ценами/длительностью, CTA «Откройте через Telegram» — `hud-metal-force`,
  белая пилюля, min-height 44px, transition transform .2s (computed) — ок.
- Артефакт harness: в bodyText локальной копии первой строкой виден исходник
  inline-скрипта (`onload=…__resolveTelegramReady…`) — в проде через curl-чистый
  index такого текста в DOM нет; помечен как harness-артефакт, не прод-баг.

## Тик 11: harness закодирован + роут календаря

- `ops/visual-harness.sh` — одна команда: копия dist → инъекция мока после
  telegram-web-app.js → mint initData через сервер (или PHI_INITDATA_FILE) →
  proxy-сервер на 127.0.0.1:8931 (PHI_PORT), trap-cleanup. Поднялся с первого
  раза после фикса PATH (mint через jump занимает ~15 с).
- Home (новый wasm): `.uikit-events-empty` тёмная dashed, support — hud-glass pill.
- Клик по карточке «Календарь мероприятий» (snapshot ref) → роут календаря:
  заголовок «📅 Календарь мероприятий», пустое состояние «События скоро появятся —
  следите за анонсами», error-боксов нет (API через прокси отдала пустой список
  успешно), карточек 0 — корректный empty-стейт после sweep'а токенов.
- Артефакт: в bodyText harness-страницы виден исходник inline-скрипта
  (`onload=…__resolveTelegramReady…`) первой строкой — в прод-сборке через
  curl такого не видно по DOM-тексту; пометить как harness-артефакт, не прод-баг,
  перепроверить на следующем визуальном прогоне.

## Тик 10: локальный harness — работает (с оговоркой про tgUser)

- Метод: копия dist → мок-скрипт вставлен в index.html сразу ПОСЛЕ тега
  telegram-web-app.js (+интервал-переутверждение 17 мс) → python http.server
  на 127.0.0.1:8931 с прокси `/api/*` на прод.
- Результат (evaluate в neo): загружен актуальный wasm `e0976822…`;
  `.uikit-events-empty` — bg rgb(10,10,10), border dashed, color rgb(166,166,166);
  `a.uikit-support-btn` — hud-glass, bg rgba(0,0,0,.4), radius 999px,
  transition transform .18s; `.uikit-events-all` — ghost pill, тот же transition.
  Скриншот home просмотрен агентом inline (PNG в репозиторий не пишем: путь
  screenshot в neo не сохраняется, только inline/part-bytes).
- Оговорка: `tgUser` в evaluate остался null — мок не удержался (telegram-web-app.js,
  видимо, защищает WebApp-объект от перезаписи). Home при этом рендерится и без
  юзера (публичные данные), классы UI Kit доказаны на новом билде. Для
  персонализированных экранов нужен другой путь (реальный Telegram или dev-login).
