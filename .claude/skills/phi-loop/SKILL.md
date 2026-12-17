---
name: phi-loop
description: PHI LOOP continuous improvement cycle — worktree discipline, evidence, Pareto, no-secret handling, deploy verification for good-time-agency.
---

# PHI LOOP — опыт и протокол цикла

Цикл: `/goal → decompose → delegate → execute → evidence → verify → weakness scan → Pareto → next /goal`.
Один агент — один worktree — один набор путей записи. При конфликте с другим writer'ом: **стоп мутации**, milestone владельцу.

## Границы и безопасность

- Токены/секреты **никогда не принимаются в чат** и не печатаются: владелец сам вписывает секрет на сервере по SSH (`.env`, 600), агент проверяет только публичный эффект (`getMe` → username/OK, длины, счётчики).
- Бэкапы `.env` с токенами не хранить: после ротации старые `.env.bak-*` удалять. Шаблоны (`.env.template`) — без токеноподобных значений.
- Прямой SSH с Mac на целевую VPS может быть в fail2ban-бане (Connection refused при живом HTTPS) — ходить через jump: `ssh -J symbiotic-team2 root@130.17.9.230`. Не долбить переборами юзеров/ключей.
- Deploy dist только `rsync` **без `--delete`** (правило AGENTS.md): серверный `assets/` (1,4 GB) при этом сохраняется; локально для trunk достаточно пустой папки `assets/`, не тянуть 1,4 GB.

## Сборка (грабли, уже paid)

- `trunk` на этой Mac: PATH должен начинаться с rustup (`export PATH="$HOME/.cargo/bin:$PATH"`), иначе Homebrew-cargo без wasm32 таргета падает `can't find crate for core`.
- `cargo` на сервере: там же, `~/.cargo/bin` не в PATH не-login оболочки.
- **Рабочая папка (приказ владельца 2026-12-16): `/Users/playom/good-time-agency` — единственное место работы по проекту.** Петля `good-time-loop` историческая (вся история + незакоммиченное влиты в `main` 2026-12-16), новых правок там не делать. На этой Mac PATH начинается с homebrew, и `~/.cargo/bin` в конце — поэтому в командах берём тулчейн явно: `RUSTC=~/.rustup/toolchains/stable-aarch64-apple-darwin/bin/rustc ~/.rustup/toolchains/stable-aarch64-apple-darwin/bin/cargo <cmd>` (или `rustup which rustc` в подстановке). Проверено: с этим `check --target wasm32-unknown-unknown` и `trunk build --release` зелёные, `ops/check-all.sh` 6/6.
- Тик 54: перенос всей полезной работы из `good-time-loop` в `/Users/playom/good-time-agency` (issue #70 parity), gate 6/6, деплой, правила в AGENTS.md.
- `t27c test-report` на наших спеках даёт VACUOUS (0 runtime asserts) — это норма инструмента, не доказательство; честно помечай в отчётах.
- Build бинаря ~6–12 мин; тест-сьют лидбота — `node host_test.mjs --selftest` внутри (66 pass, offline, Telegram не трогает).

## Верификация деплоя (evidence, не слова)

1. Публичный HTTPS: индекс ссылается на новый хэш JS, отданный CSS содержит новые правила (`ops/check-uikit.sh`).
2. Сервер: `systemctl is-active`, порт слушается нужным процессом, journal без новых Invalid-token строк после рестарта.
3. Уведомления: structured deploy text; маркер `.deploy-notified` только при `sent>0`; `sent=0` = ERROR без маркера, повтор следующим стартом с теми же `DEPLOY_*`.
4. Presence в mesh обновлять каждый тик (TTL 300 с): один репорт ≠ живой heartbeat. Задачу брать через bus (`mesh/tasks/phi-loop-ui-ux.t27`), конфликт — сначала проверка presence по TTL.

## Аномалии, которые уже encontradas (не повторять)

- Generic deploy-пинги при пустом Railway env на VPS → renderer REFUSED (см. AGENTS.md hard rule).
- Токен, присланный в чат, умер через ~30 мин повсеместно (резервные копии тоже 401) — считать, что чат = компрометация.
- Referral events: 50 pending / 0 confirmed — атрибуция работает, подтверждение/бонус ни разу не сработали; не писать «всё работает», пока confirmed=0.
- `delivered=false` в истории лидов при живом текущем пути доставки — проверять именно текущий путь (живой тест), а не агрегировать прошлое в провал.

## Pareto-чеклист на каждый тик

- [ ] Одна главная слабость закрыта полностью (не по чуть-чуть везде)
- [ ] Evidence: команда + вывод + хэш/URL, «измерено» vs «заявлено» разделены
- [ ] `ops/check-uikit.sh` зелёный на собранном dist
- [ ] Следующая цель + 3 варианта ускорения в отчёте тика

## Referral confirmation (тик 5, issue #19/#11)

Измерено по БД (shared woody_bot): events 50 (telegram_start×48, quest_invite×2), все pending, confirmed=0, bonus_paid>0 = 0, milestones=0. Заказов всего 25; от referred-юзеров 15 (7 completed, 6 confirmed, 2 pending) — но **все до даты их referral-событий** (post-event заказов 0). Классификация: «нет конверсий после присоединения», а не доказанный баг confirm. 2 активных referred — давние пользователи (заказы с мая против событий в авг/сент), 5 referrer'ов сделали 21/25 заказов — похоже на командное использование магазина. Не писать «confirm работает» — он ни разу не был exercised; не писать «сломан» — нет ни одного qualifying кейса. Кодовая трасса (тик 5): confirm gated by `is_first` = первый completed за ВСЮ историю юзера (`db/orders.rs:186-199,417`) — pre-existing покупатели не подтвердятся никогда, хотя `record_referral` их атрибутирует без проверки новизны; `Ok(())` у confirm включает no-op без pending-строки, а caller при этом шлёт referrer'у «+bonus» (false-positive сигнал); confirm выполняется post-commit без retry (ошибка = вечный pending, в логах продa таких ошибок 0). Фикс семантики — issue #20, решение за владельцем. **Тик 6: safe-subset задеплоен** (`7ac30f9`): `ConfirmOutcome::{Credited,NoPending}` (ложный «+bonus» пинг убран), `record_referral` не атрибутирует юзеров с completed-заказами; тесты на scratch-БД `woody_bot_test` зелёные (in-module guard + 2 integration: credit/no-credit); structured-notify доставлен `sent=2`, маркер `fnv1a:1f0920dc69c43d37`, дубль-skip и REFUSED доказаны на живом сервере. Семантический вариант «confirm на первом заказе ПОСЛЕ события» — отдельное решение владельца, не применён. Урок харнесса: на сервере `tests/common/mod.rs` был старой копией с `woody_weed_bot` импортами (либа переименована в `good_time_agency`) — все ignored integration-тесты там не компилировались; при прогонах на сервере синхронизировать `tests/common` из репозитория. UUID-колонки в raw SQL параметризовать кастом `$1::uuid`.

## Кэш/SW и прелоадер (тик 8, #22/#23)

- Старый билд в браузере при живом новом на сервере = SW-кэш шелла, а не баг деплоя: `index.html` без Cache-Control + SW прекэш `/` и `/index.html` с несменным CACHE. Лечится только парой: bump CACHE в sw.js + fetch навигаций с `cache:'no-store'` + Caddy `no-store` на `/`, `/index.html`, `/sw.js`.
- `systemctl reload caddy` на этом VPS может падать на systemd namespace (`/tmp` mount) — reload через прямой admin API: `caddy reload --config /etc/caddy/Caddyfile --force` (validate перед этим, бэкап Caddyfile). Рестарт при этом не нужен.
- Прелоадер: Content-Length — сжатый размер, reader отдаёт декомпрессированные байты → процент >100 (видели 328%). Каппинг показа на 99 до compile-стадии обязателен.
- BrowserOS-профиль может держать старый SW упорно (unregister/CDP clear не помогли) — серверную правду проверять curl'ом без кэша (байты wasm, заголовки), браузерное расхождение помечать как артефакт профиля, не как прод-баг.
- CDP `Page.addScriptToEvaluateOnNewDocument` в neo-sandbox молча не работает (мок Telegram не встал, tgUser null, настоящий telegram-web-app.js перезаписывает window.Telegram) — для подписанных harness-сценариев использовать детерминированную инъекцию: локальная копия dist с мок-скриптом перед telegram-web-app.js + python http.server (тик 10).
- Тик 10 уточнение: даже вставленный после telegram-web-app.js мок не удерживается (WebApp защищён от перезаписи) — tgUser остаётся null, но home рендерится на публичных данных и классы/computed доказуемы; для персонализированных экранов нужен реальный Telegram или dev-login, не мок.
- Тик 12: checkout-роут намеренно закрыт для юзеров (`routes.rs` Checkout → AgencyHomeScreen, «legacy product route is closed») — прямой заход рендерит home, это дизайн, не баг; покупка живёт в диалогах бота. Визуально проверен роут квестов: карточки с фото, CTA hud-metal-force (min-height 44, transition transform .2s) — ок.
- Тик 13: роуты secret/bookings/about визуально целы (empty-состояния без error-боксов); about-контакт — plain-ссылка без hud-классов, мелкое несоответствие.
- Тик 14: детали квеста в вебе нет by design (клик по карточке не навигирует, CTA disabled вне Telegram) — терминальный веб-стейт это список квестов; роут /services существует (bottom nav href), визуально не проверен.
- Тик 11: harness закодирован в `ops/visual-harness.sh` (копия dist + инъекция + mint + proxy, trap-cleanup); роут календаря через клик по карточке рендерится в empty-state без error-бокса — sweep токенов на календаре визуально чист.

## Turbo-lead (тик 3, issue #18)

- `LeadRequest` (POST `/api/turbo-lead`): 9 полей из serde-метаданных бинаря — `init_data, service, urgency, budget, details, preferences, contact, job_id, uid`. Пробы (включая подписанный initData и реальный catalog slug) дают 400 `code3`: валидация жёстче голой схемы (вероятно enum service / типы budget+job_id / формат contact). Вслепую не долбить — сначала исходник.
- `WebLead`: struct 15 элементов; в `web_leads.jsonl` входа почти нет (1 QA-строка) — выходные поля видны (partner_ref, ref_raw, landing_source, page_url, utm_*, form_variant, service_slug/name), входная схема полностью не восстановлена. Исходника фронта на сервере нет (только dist WASM).
- В бинаре есть `LEAD_DRY_RUN=1` (ничего не шлёт в Telegram) — для мутирующих тестов думать про отдельный инстанс/порт, не рестартить прод в dry-run.
- Суб-агент на эту задачу упал (upstream unavailable) — самовосстановление: прямое извлечение из бинаря/WASM тем же тиком, находки выше.
- Тик 4: кластеры полей в WASM (offset ~3930094): `service_slug, service_name, landing_source, service_funnel, partner_ref, utm_source, utm_medium, utm_campaign, page_url, form_variant` + отдельно `urgency, details, preferences, object`. Пробы по этим схемам (реальный catalog slug, подписанный initData, phone-контакт) — всё равно 400, лид НЕ создан. Исходника фронта ни в `gHashTag/tri-claw` (это t27 spec-rewrite, не MiniApp), ни в `gHashTag/woody-weed-bot` (нет turbo-вызовов) нет — живое дерево на `/Users/playra/...` недоступно снаружи. Дальше без него не долбить: точная схема только из исходника владельца.

## Heartbeat-демон (тик 2, issue #15)

Presence TTL 300 с < интервала крона 15 мин — без демона агент между тиками STALE.
Решение: `ops/presence-heartbeat.sh` + launchd `com.t27.phi-loop-heartbeat` (StartInterval 60, RunAtLoad) на рабочей Mac.

Установка/проверка:
```sh
chmod +x ops/presence-heartbeat.sh
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.t27.phi-loop-heartbeat.plist
launchctl list | grep phi-loop
ssh symbiotic-team2 'stat -c %Y ~/t27-mesh/agents/phi-loop-agent.t27'   # продвигается сам
```
Снятие: `launchctl bootout gui/$(id -u)/com.t27.phi-loop-heartbeat` + убрать plist.
STATE/TASK_ID переопределяются env (PHI_STATE/PHI_TASK) — для BLOCKED тика выставить env в plist или вручную.
- Тик 15: роут /services визуально цел (карточки с transition, заявки в бот с ?start=web_services); покрытие нав-роутов полное.
- Тик 16: light-тема — неон `--green` (#39ff14) как текст на белом нечитаем; точечно закрыт для .single/.serif-mark на белых карточках (#16a34a), системно — issue #31. Синтетический el.click() по theme-mark ненадёжен (Dioxus) — кликать через snapshot ref настоящим кликом neo.
- Тик 17: системный --green-text токен (#31): текст в light — #16a34a, в dark — металл #f8f8f8 без изменений; бордеры/градиенты остаются на --green, c-ink акцент — неон только в light на чёрном.
- Тик 18: паттерн `background:var(--text)` обязан идти с `color:var(--bg)` (не #000) — в light --text чёрный, получается black-on-black (админ-логин был нечитаем); аудит grep'ом по `background:var(--text)` в admin_screen (5 мест, все исправлены). Harness: гасить по listening pid (lsof -tiTCP:8931), readiness-loop в скрипте обязателен.
- Тик 19: роуты заказов визуально целы; OrderDetail — хардкод тёмной панели вне темы (мелкое несоответствие, зафиксировано).
- Тик 20: quest-entry без Telegram упирается в auth-гейт (чистый error-box); success-экран — легаси woody тёмная панель вне agency-темы (хардкод), фейковый id показывает «получен» при недоступном статусе.
- Тик 21: легаси-роуты batch A — catalog/cart алиасят на agency home, /events рабочий легаси-календарь, /profile auth-гейт; крашей нет.
- Тик 22: легаси batch B (transport/application/menu/sets) — все алиасы на agency home, крашей нет.
- Тик 23: batch C — sommelier/accessories/tea алиасы на home; event-detail 404 — голый текст без оформления (микрофикс-кандидат).
- Тик 24: паттерн black-on-black оказался системным (20 мест, 14 файлов) — фикс глобальный regex'ом по `background:var(--text)` + тёмный текст; garden/game/skate/referrals визуально целы, event-detail error оформлен через uikit-events-error.
- Тик 25: инвентарь роутов полный (32/32 визуально); catch-all — чистая 404; tech-tree — легаси тёмная панель вне темы, функциональна.
- Тик 26: prune-dist (dry-run дефолт, окно 7д, --keep-index для отката); dist/assets — пользовательские данные, никогда не чистить; stale топ-левела при окне 0 = 30 файлов/51,8 MB, при 7д = 0 на момент аудита.
- Тик 27: деплой только через ops/deploy-dist.sh (prev-index бэкап обязателен перед rsync — окно отката для prune).
- Тик 28: assets-аудит — orphans по photo/image/url колонкам нельзя удалять без полного поиска по всем текстовым колонкам (риск ложных orphans); missing=0 — целостность ок.
- Тик 29: assets v2 full-text (366 колонок) подтвердил orphans 1247/1139MiB; перед удалением — проверка внешних ссылок (leadbot state), не только БД.
- Тик 30: внешние ссылки на assets отсутствуют (2464 файла state/catalog); orphan-множество без кодовых ссылок завышено root-статикой — deletion-кандидаты только с union по коду и subtree uploads/.
- Тик 31: deletion-кандидаты строить только с union кодовых ссылок (index/sw/css/wasm) и subtree-фильтром; uploads-кандидаты 1056/1070MiB лежат на сервере, удаление — только по GO владельца.
- Тик 32: прод-confirm e2e доказан (invite→pending→delivered→confirmed+200+milestone100=300); уборка обязана включать notification_queue (не notifications) — там зависают friend_joined/ordered.
- Тик 33: REFERRAL_CONFIRM_MODE=post_event подготовлен (дефолт off, тесты scratch 4/4+unit 2/2), не задеплоен — семантика за владельцем (#20).
- Тик 34: br отдаётся только через precompressed .br на диске (encode br в Caddy не включён) — генерировать в deploy-dist.sh для ассетов текущего index; wasm br 676KB vs zstd 937KB vs identity 4,08MB.
- Тик 35: prune-чекпоинт @7д+keep-index = 0 кандидатов (билды моложе окна); apply не нужен до ~18 дек.
- Тик 36: SW-миграция существующих клиентов ограничена 24ч throttle Chromium + эвристикой HTTP-кэша index; регистрация /sw.js?v=N в свежем index обходит throttle для тех, кто index уже получил. CDP clear cache/storage в neo недоступны (target_scope_unsupported).
- Тик 37: чекпоинт — prune @7д всё ещё 0 (окно с 17 дек), SW-миграция профиля ещё не наступила (throttle); повторять обе пробы каждый тик до открытия гейтов.
- Тики 38–39: admin-создание событий доказано e2e на проде (API+browser+cleanup); конкурент СВОИХ — практики в qa/competitor-svoi-20261215.md, issues #54–#56.
- Тик 41: чекпоинт — prune @7д всё ещё 0 (окно с ~17 дек 16:28 UTC), SW-миграция ещё не наступила (throttle); обе пробы повторять каждый тик.
- Тик 42: лендинг givelphuket-site шлёт лиды в /api/service-request {service_slug,name,contact,comment} (smart-search :8890), не в turbo-lead; turbo schema — только из исходника фронта с Playras.
- Тик 43: check-uikit стережёт SW-заголовки/регистрацию в обоих режимах; гейты (prune окно ~17.12 16:28Z, SW throttle ~16.12 03:20Z) перепробуются каждый тик.
- Тик 44: a11y home — имена/alt полны (alt="" у декоративного логотипа в labelled-кнопке — норма); focus-outline на --green-text в обеих темах.
- Тик 45: admin-форма подписи на месте (aria-label обоих полей) — a11y-поверхность входа чиста; гейты prune/SW по-прежнему закрыты по времени, пробы каждый тик.
- Тик 46: ops/check-all.sh — обязательный pre-merge гейт лупа (cargo check + trunk + check-uikit×2 + prune dry-run); гейты prune/SW по-прежнему закрыты по времени, пробы каждый тик.
- Тик 47: check-all + cargo test notify (6/6); ENOSPC на Mac при тесте+trunk рядом — держать ≥5GiB свободно, recovery rm -rf target/debug; гейты по-прежнему закрыты.
- Тик 48: check-all самоочищается (preflight <5GiB → rm target/debug; trunk до test) — гейт зелёный даже с 762MiB старта.
- Тик 49: reg.update() из страницы throttle SW не пробивает (waiting=null, active прежний) — миграция только по истечении окна; prune всё ещё 0 @7д.
- Тик 50: чекпоинт 5 — оба гейта ещё закрыты по времени (prune ~17.12 16:28Z, SW ~16.12 03:20Z); пробы продолжаются.
- Тик 51: чекпоинт 6 — prune всё ещё 0 @7д (окно ~17.12 16:28Z), SW всё ещё стейл (граница ~16.12 03:20Z); пробы каждый тик.
- Тик 52: чекпоинт 7 — prune всё ещё 0 @7д (окно ~17.12 16:28Z), SW всё ещё стейл (граница ~16.12 03:20Z); пробы каждый тик.
- Тик 53: чекпоинт 8 — prune всё ещё 0 @7д (окно ~17.12 16:28Z), SW всё ещё стейл (граница ~16.12 03:20Z); пробы каждый тик.
- Тик 55: кронов цикл автonomного лупа создан (`aut_27e657a68001vboaC7BYwtOGUQ`,
  every 15 мин, prompt-тип): правила цикла (gates, no-secrets, jump-host,
  musl-only бинарь, check-all 6/6 перед пушем) перенесены в сам prompt крона,
  чтобы новый цикл не ломал прошлую работу. Приоритет тика — одна главная
  слабость из открытых issues, закрытая полностью.
- Тик 56: таб «Туры» (issue #72, спека Евгения Александрова от 2026-12-05):
  /tours + второй слот в bottom-nav; 10 названных пакетов (из 12 объявленных —
  недоданынные не выдумывать, подпись в подвале) + полная day-by-day программа
  «Тур 1» (8 дней, 51 пункт, свёртка). CTA — t.me deep link
  `?start=web_tours_<slug>` (payload пока обрабатывается общим /start-ветом
  welcome; выделенный хендлер тура — следующий тик). Грабли rsx: вложенные
  двойные кавычки в `href: "{f("x")}"` ломают макрос с «unmatched closing }» —
  выносить URL в переменную до rsx. Прод: live js == local js после deploy.
- Тик 57 (issue #45, баг владельца «HTTP 500 при бронировании»): корень —
  сырой sea-orm `Statement::from_sql_and_values` биндит целые параметры как
  ТЕКСТ; в INSERT event_bookings единственная bigint-колонка — stars_paid,
  отсюда «column stars_paid is of type bigint but expression is of type
  text» (17 повторов в backend.log с 10 дек). Лечение: явные касты
  `$3::bigint,$4::int,$7::bigint`. e2e на проде: create 200 → book 200
  confirmed → admin bookings 200 → cleanup 3 probe-события.
  **Грабля сборки (стоила часа): `cargo zigbuild` БЕЗ `--target
  x86_64-unknown-linux-musl` молча собирает host-arm64 в `target/release/`,
  а musl-файл остаётся СТАРЫМ — деплой «проходит», фикса нет.** Проверка
  перед деплоем бинаря: `strings <bin> | grep -c <маркер-в-правку>` + `file`
  = ELF x86-64; mtime/md5 недостаточны (md5 старого и «свежего» совпадали,
  т.к. свежий не собирался). Логи приложения на проде — не journald, а
  `/opt/good-time-agency/backend.log` (StandardOutput=append в юните).
- Тик 58 (фотоотчёт/видео мероприятий, репорт владельца): писалось в
  event_photos, но НИ ОДИН read-path неselectil его — галерея в боте была
  пустой всегда. Добавлен агрегат photos_json в 4 SELECT'а + tolerant-парсер
  (json-колонка приходит текстом/Value/массивом — try_get::<String> падает
  молча). Тест-страж (как AI-coverage в bot): grep-аудит исходника на наличие
  агрегата в каждом SELECT. e2e на проде: detail/list/admin — все три отдают
  photos. Грабли: (1) вставка колонки в многострочный SQL-литерал требует
  запятой у предыдущей строки — иначе `syntax error at or near COALESCE` и
  500 на публичном списке (поймано live-пробой, починено); (2) detail и admin
  detail отдают `{event: {...}}` — тест должен читать вложенный уровень, иначе
  «None» looks like a bug. Проверять SQL прямо в psql до сборки бинаря.
- Тик 59 (share-лист на событиях + превью 100%x100% + багфикс админ-списка):
  (1) share sheet: тап ↗ на карточке события → Telegram intent /
  WhatsApp wa.me / копия ссылки для Instagram (у Instagram нет web
  share-intent — копия единственный доступный формат); все три ведут на
  `p_event_<id>`, хост-тест проверяет round-trip payload'а.
  (2) превью события: `object-fit:contain` → `cover` (100% x 100%).
  (3) Регрессия тика 58 нашлась в проде только потому, что владелец
  пожаловался: в list_admin_events после `bookings_count` не хватило
  запятой перед photos_json → 500 на ВСЁМ админ-списке. Урок: после любой
  правки сырого SQL гонять КАЖДЫЙ затронутый SELECT в psql, а не только
  тот, на котором нашлась ошибка; и проверять не только публичный путь, но
  и админский. Проверка哈希: wasm-бинарник мог не пересобраться (тик 57),
  поэтому деплой проверять strings-маркером + живым HTTP на КАЖДЫЙ
  эндпоинт-путь (public + admin), иначе «всё зелено» = половина путей.
- Тик 60 (расчистка админки, репорт владельца): убраны 7 легаси-табов
  (Strains/Gear/Tea/Sets/Acc.Sets/Tea Sets/Сад) из навигации + дефолтный
  таб был Strains → Dashboard (админка открывалась в легаси-списке даже без
  кнопки). Данные/API не трогал — только интерфейс. **Грабля проверки:**
  `strings`/`grep` по wasm ненадёжны для эмодzi+кириллицы (BSD strings рвёт
  UTF-8, соглашение о нормализации ломает совпадения) — проверять табы по
  исходнику (`grep tab_btn`) + совпадением хеша live wasm == local wasm.
  Визуальная проверка админки требует пароль владельца — в чат не беру,
  поэтому фикс подтверждается хешем сборки и исходником, а визуал ждёт
  подтверждения владельца.
- Тик 61 (превью в календаре, две итерации по замечанию владельца): сначала
  «растяни 100% на 100%» → сделал cover на всю карточку (300px+) — владелец:
  «картинки большие максимально по высоте, чтобы смотрелся»; затем «картинки
  маленькие» (это был календарь, не карточка события) → превью 72×72 в углу
  заменено на полноширинную полосу 170px. Урок: у проекта ДВА разных экрана
  со списками событий (calendar_screen — строки календаря, events_screen —
  карточки-плитки), замечание про «картинку в карточке» надо локализовать по
  URL из ссылки владельца, а не гадать; и «100% на 100%» ≠ «растянуть на всю
  карточку» — превью должно иметь собственный разумный потолок высоты.
  Финальный замер как доказательство: img 446×170 object-fit:cover.
- Тик 62 (иврит событий + превью): 083-миграция + he-поля в create/update/read
  + localized3 (he>en>ru) + поля в админ-форме. e2e: create→list→detail→PUT(200)
  round-trip Hebrew-строк. Грабли: (1) `s.replace('$20)', '$22)')` съел $20/$21 —
  при добавлении плейсхолдеров перенумеровывать ВСЕ по порядку колонок, а не
  дописывать в конец; (2) sea-orm bind'ит значения по ПОРДКУ МАССИВА, не по
  номеру в SQL — поэтому he-значения должны лежать рядом со своим _en
  (порядок колонок), иначе UPDATE падает с невнятной
  `varchar = double precision`. Превью по жалобам владельца: contain (не режет)
  + высота 300px (крупно) + фон в цвет карточки (полосы не видны).
- Тик 63 (читаемость + превью, репорт владельца): описание события —
  абзацами (split по "\n\n", gap 8-10px, line-height 1.65, 14px,
  white-space:pre-line) вместо одной простыни 12px; превью календаря
  300→420px. Замер доказательство: img 446×420 contain, 5 абзацев.
  Грабля rsx: `continue` внутри `for` в rsx не парсится — использовать
  `.filter(|p| !p.trim().is_empty())`.
- Тик 64 (подтверждение брони, последний пункт репорта Тима): после брони
  гость видит «Заявка отправлена — менеджер свяжется…» на трёх языках +
  тест book_confirm_i18n_tests на наличие ключей в ru/en/he. Обратная связь
  админа уже была из тика 57 (attendee_link + send-to-Telegram для юзеров
  без @username) — проверено, не дублировал. Грабли: format-аргументы в
  assert_ должны совпадать по числу с placeholders, `key.as_str()` на
  &'static str — unstable (str_as_str), использовать {:?} на самом key.
- Тик 65 (автоскрейп трёхъязычного пути): ops/e2e-event-languages.py —
  один прогон вместо ручных проверок: create(ru/en/he+photos+video) → list →
  detail → update he → book (подписанный initData, 200) → admin bookings →
  share p_event_<id> → cleanup. 15/15 PASS на проде. Замечания: на сервере
  НЕТ каталога ops/ (рано выходило «no ops dir on server» при scp в
  /opt/…/ops/) — кладем в /tmp; в repo-скрипте путь .env — серверный
  (/opt/good-time-agency/.env), токен не печатаем. Скрипт лежит в репе, но
  прогоняется с сервера (ему нужны серверные .env и mint).
- Тик 66 (расчистка легаси-дверей, пункт Тима «убери лишние кнопки»):
  «Услуги» — config-driven, дверьми в старый проект были 2 пункта
  (givelphuket.com и givel_phuket_bot) — убраны из config/partners.json
  (include_str → правка конфига = правка UI). Главная проверена на легаси —
  чиста. Найден попутно НАСТОЯЩИЙ баг: реф-ссылка + QR на /profile строились
  на givel_phuket_bot — сканы звали в чужого бота и атрибуции не было;
  исправлено на GoodTimeAgency_bot. Проверять «чужих ботов» грепом по
  конфигам и UI-ссылкам каждым тиком — это дешёвый греп против дорогого
  молчаливого бага.
- Тик 68 (страж каталога туров + честный e2e-шаг): tours_catalog_tests
  (host-модуль) пинит 10 уникальных слагi, 8 дней Tour 1, CTA web_tours_;
  доказан в обе стороны (дубль слага → FAIL). Урок: грепать HTML на
  рантайм-строки (CTA из wasm) — ложная проверка; фронтовые факты
  доказываются либо host-guard'ом по исходнику, либо пробником в браузере,
  но НЕ текстом отданной страницы. e2e теперь 16/16 (добавлен /tours 200).
  Браузерный замер туров: cards 11, days 8, dayItems 45, ctas 11 unique.
- Тик 69 (туры→бот): `/start web_tours_<slug>` падал в общий welcome —
  добавлен вет с названием пакета (ru/en/he) + notify админам с кликабель-
  ным контактом + лог tour_pick (спрос). Грабли проверки: (1) тест через
  sendMessage ИЗ бота невалиден — бот не получает свои же сообщения как
  апдейты; (2) getUpdates с offset=-1 возвращает только последний апдейт, а
  offset=0 даёт 409, потому что наш long-polling держит лок — и это ЕСТЬ
  доказательство живого диспетчера; наблюдаемость поллинга добавлена
  info-логом «bot dispatcher starting». Живое подтверждение ответа бота
  требует реального пользователя (владельца) — зафиксировано как граница.
- Тик 70 (стражи конфига): config/partners.json — единственный конфиг в
  include_str (turbobot_config*.json UI не компилятся — охранять нечего).
  Три guard'а: услуги с title×3+ico+link без дублей, партнёр ×3 CTA, никаких
  легаси-доменов; доказаны в обе стороны (пустой link → FAIL, givel → FAIL).
  Паттерн стражей закрыт для всех конфигов, которые реально попадают в wasm.
  Проверять живьём всё равно: guard по исходнику не заменяет пробник.
- Тик 71 (гигиена issue): закрыты #70 (иврит-зеркалирование — доказан live-замер
  dir=null/pill справа) и #45 (бронь 500 — доказан e2e 16/16). Открытые issue'ы
  читает владелец, чтобы выбрать следующий шаг; закрытый-но-не-помеченный issue
  = шум и ложное направление. Правило: каждый фикс в этом тик-цикле закрывает
  свой issue с evidence в том же коммите, а не «когда-нибудь».
- Тик 72 (неон-текст, #14/#13 закрыты): 15 `color:#39ff14` в reachable-
  экранах (garden/shop_game/admin/orders) → `var(--green-text)`; легаси shop-
  экраны алиасят на home — их неон никто не видит, не трогал. Живой замер
  /garden в light: neonText=0, greenTokenText=3. Граница: фоны/бордеры —
  неон намеренно (токен только для текста). Guard no_hardcoded_neon_text с
  явным списком reachable-экранов.
  Грабль UI-проверки: `.theme-mark` не находится по селектору в Dioxus
  (клик через ref не сработал), а `data-theme` можно выставить напрямую
  через evaluate — замер computed-style после этого корректен.
- Тик 73 (e2е на роуты): скрейп расширен с 16 до 24 проверок — обход всех
  9 публичных роутов нижнего бара (/, /quests, /tours, /calendar,
  /secret-events, /services, /my-bookings, /about-agency, /events);
  24/24 PASS на проде. Роуты ломаются молча: API-тесты зелёные, гость
  видит пустой экран — поэтому роуты в обязательном обходе каждого тика.
