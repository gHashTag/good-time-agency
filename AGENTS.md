# AGENTS.md — Good Time Agency

Контекст для AI-агентов, работающих с этим проектом. Сохраняет "боль", чтобы не повторять одни и те же ошибки.

> **СТАТУС (решение владельца, 2026-12-05): основной бот этого проекта — `good-time-agency`, НЕ `woody-weed-bot`.**
>
> - Идентичность: package `good-time-agency`, бины `good-time-agency` / `good-time-agency-server`; `/api/ping` и `/health` отвечают `service: "good-time-agency"`. Lib-target `good_time_agency` — техническое имя сборки (40+ `use`, RUST_LOG-фильтр, Trunk target), не бренд.
> - GitHub-репозиторий `woody-weed-bot` СОХРАНЁН, решение об удалении отложено владельцем 2026-12-06 (выбор «Не удалять пока» после запроса; права `delete_repo` у gh-токена нет, device-flow не был завершён). Все ЛОКАЛЬНЫЕ копии удалены 2026-12-05/06: рабочее дерево, `.archived-2026-12-05`, git-bundle `woody-weed-bot-backup-20261108T025704.bundle`, каталог-сирота `woody-weed-bot-restore`. На GitHub остались 61 веток: `chore/repo-hygiene` @ `10eb96a` (финальный архивный коммит) + 9 `archive/*`. Ветка `archive/rescue-presale-dirty-restore-20261129` санитизирована 2026-12-06 (git-filter-repo, 908 коммитов переписаны, токен заменён на `[REDACTED-ROTATE-IN-BOTFATHER]`, новый tip `423e0f5c`, blob/message hits = 0). Вне гита сохранены только пользовательские аплоады/скриншоты и restore-заметки: `/Users/playra/wwb-uploads-preserved-2026-12-05` (`uploads/`, `screenshots/`, `restore/RESTORE_NOTES.md` — внутри заметок лежала копия сгоревшего токена, файл не печатать).
> - ⚠️ СЕКРЕТ СГОРЕЛ: токен бота `@WoodySelectBot` лежал открытым текстом в `RESTORE_NOTES.md` и тем самым попал на GitHub (ветка `archive/rescue-presale-dirty-restore-20261129`, blob `9ac9e8e`; 2026-12-06 история ветки переписана, токен вычищен, но blob-ссылка и факт утечки остаются в этой заметке). Токен считать скомпрометированным: при следующем использовании бота — пересоздать токен в BotFather. Проверено 2026-12-06 запросом `getMe` (значение токена не печаталось и не попадало в argv): Telegram отвечает `401 Unauthorized` — токен уже отозван, ротация сводится к созданию нового. Решение владельца 2026-12-07: ротация НЕ нужна — токен тестовый, бот `@WoodySelectBot` в проде не используется (DECISION: NO_TOKEN_ROTATION_TEST_TOKEN_CONTINUE).
> - Device-flow `gh auth refresh -s delete_repo` — 9 попыток 2026-12-05/06, все провалились; причина системная, не случайная: одноразовый код живёт ~15 минут, а ход агента занимает 10–30 минут — код всегда мёртв к моменту клика в браузере. Вторичные причины: закрытый stdin (`printf '\n' | gh auth refresh`) даёт `context deadline exceeded` (лечится `sleep 900 | gh auth refresh …`); endpoint GitHub периодически отдаёт HTTP 502 и `failure?reason=not_found`. Рецепт на будущее: агент выдаёт свежий код, владелец подтверждает его на https://github.com/login/device В ТЕМ ЖЕ ХОДУ (≤15 мин), ЛИБО удаление через GitHub UI (Settings → Danger Zone → Delete repository), ЛИБО PAT с правом `delete_repo`.
> - Railway удалён (`/health` → 404 "Application not found") — не использовать.
> - Реальный деплой: `rsync dist/` → `givel-vps:/opt/good-time-agency/dist/` (без `--delete`), затем `systemctl is-active caddy givel-leadbot`.
> - Все упоминания ниже `woody-weed-bot`, Railway, TURBOTBOT, `/opt/woody-weed-bot`, `woody-weed-bot.service` — исторический легаси, не текущее состояние.

## 📁 ЕДИНАЯ РАБОЧАЯ ПАПКА (hard rule, 2026-12-16)

**Вся работа по good-time-agency ведётся ТОЛЬКО в `/Users/playom/good-time-agency`.**

Приказ владельца 2026-12-16: «найти всю полезную работу по good-time-agency,
положить в эту папку и вести всю работу внутри».

- Каноничный клон: `/Users/playom/good-time-agency` — origin
  `https://github.com/gHashTag/good-time-agency`, ветка `main`, рабочий
  клон ВЛАДЕЛЬЦА. Все правки — коммиты — пуш идут отсюда.
- `/Users/playom/good-time-loop` (worktree `loop/ui-ux-pareto-20261215`,
  петля PHI LOOP тиков 1–53) — **историческая зона, новых правок не делать**:
  вся её история влита в `main` (проверено: `git merge-base --is-ancestor
  origin/loop/ui-ux-pareto-20261215 main` → ok), незакоммиченная работа
  перенесена патчем `git diff` 2026-12-16 (share-intent fix #69-область,
  rtl fix #70, harness fix, check-uikit правило). Удаление worktree — по ГО
  владельца, не по своей инициативе.
- Любая новая задача: `cd /Users/playom/good-time-agency` → ветка/коммит от
  `main` → гейт `ops/check-all.sh` (6/6 PASS) → `ops/deploy-dist.sh` (rsync,
  БЕЗ `--delete`) → пуш в `main`.

## 🥖 Урок: клиенты видели СТАРУЮ сборку — причина была не в SW, а в устаревшем `index.html.br` (2026-12-16)

Симптом: деплой «прошёл» (`live js == local js`, curl без `Accept-Encoding` показывает
новый HTML), но владелец и браузеры продолжали видеть дизайн/логику 5-дневной
давности; в браузере грузился wasm `9c8c911c…` при живом новом на сервере.

**Настоящая причина:** Caddy раздаёт `file_server { precompressed br zstd gzip }`.
`rsync` без `--delete` кладёт свежий `index.html`, но лежащий рядом с ним
`index.html.br` от 11 декабря остаётся на сервере — и Caddy отдаёт **его**
всем br-клиентам (все современные браузеры и Telegram WebView). `sw.js.br` той же
сборки тащил старую логику service worker'а. `curl` без `Accept-Encoding: br`
видит свежий HTML — поэтому все проверки были зелёные, а пользователи — нет.

Диагностика (в этом порядке):
1. `curl -skI <url> | grep -i cache-control` — SPA-роуты (`/quests` и прочие) были
   БЕЗ `no-store` → эвристический кэш документа на дни. Теперь в Caddy
   `@shell path …` перечисляет все роуты + `/ /index.html /sw.js` → `no-store`.
2. `curl -sk -H 'Accept-Encoding: br' <url> | brotli -dc - | grep wasm` — сравнить,
   ЧТО реально получает браузер. Расхождение с бес-компрессионным ответом = stale sibling.
3. `ls -la dist/index.html*` на сервере — даты `.br`/`.gz` vs дата `index.html`.

Фикс (все три обязательны вместе):
- `ops/deploy-dist.sh` регенерирует `index.html.br/.gz` и `sw.js.br/.gz` при КАЖДОМ
  деплое (блок `compressed-shell`), а не только хешированные ассеты.
- Имя SW-кэша тегируется хешем сборки: `woody-pwa-v3-<wasm hash>` — было
  постоянное `woody-pwa-v3`, и cache-first ветка SW месяц кормила клиентов
  ассетами мёртвых сборок. Активация SW удаляет все прочие `woody-pwa-*`.
- Проверять деплой И через br: `ops/check-uikit.sh <url>` дополнять при
  необходимости; `curl -skI https://…/quests | grep cache-control` → `no-store`.

**Урок:** зелёный `deploy-dist: OK` НЕ доказывает, что клиенты получили сборку.
Рsync-деплой без `--delete` оставляет сжатых соседей — их надо перегенерировать
явно. Компрессия проверяется только через `Accept-Encoding`.

## Иврит: язык ≠ направление (2026-12-16, issue #70)

Переключение на иврит ставило `dir="rtl"` на `<html>` (в WASM, в boot-скрипте
`index.html`, и в обоих местах сразу) — `dir` это layout-переключатель: он
зеркалит каждый flex-row, и пилюля языка в шапке «убегала» влево вместе с
логотипом. Правильно: `lang=` + Unicode-bidi внутри LTR-контейнера, а текстовая
ориентация — точечно через класс `.lang-he` (`direction:rtl;unicode-bidi:isolate`).
Проверено в проде: на ru/en/he лого слева, пилюля и тема справа, иврит читается.

## Стек
- **Backend**: Axum + tokio-postgres + SQLx migrations
- **Frontend**: Dioxus 0.6 WASM, собирается Trunk
- **Deploy**: VPS — `rsync dist/` → `givel-vps:/opt/good-time-agency/dist/` (без `--delete`), systemd `givel-leadbot.service` + Caddy. Railway удалён (устарело); Dockerfile multi-stage — musl-сборка
- **Auth**: Telegram initData HMAC ИЛИ `X-Admin-Token` password fallback
- **Storage**: `/data/uploads/` (Railway volume), отдаётся как `/uploads/`

---

## 🖥️ Доступ к VPS (клиентская инфраструктура)

**VPS `130.17.9.230` (Fornex, "Igor's box")** — PRIMARY: systemd `givel-leadbot.service` + `watchdog.timer`, surface=VPS.

В `~/.ssh/config` уже добавлен хост:

```
Host givel-vps
    HostName 130.17.9.230
    User root
    IdentityFile ~/.ssh/id_ed25519
    IdentitiesOnly yes
    StrictHostKeyChecking no
    Port 22
```

Вход:
```bash
ssh givel-vps
# или напрямую:
ssh root@130.17.9.230 -i ~/.ssh/id_ed25519
```

Если `id_ed25519` не подходит — попробовать другие ключи из `~/.ssh/` (`zomro`, `zomro-prod`, `zomro-stage`, `elestio_key`, `id_rsa`) либо уточнить у Игоря, какой открытый ключ добавлен на этот VPS в панели Fornex.

Ключи бота живут в `/Users/playra/givel-leadbot/config.json` на этом Маке; на VPS бот уже развёрнут (systemd `givel-leadbot.service`). Ключи на VPS подхватываются из того же `config.json`, который кидается при деплое (по старой информации — `tar-over-ssh`).

---

## 🔥 Проблемы и решения (Lessons Learned)

### 1. CSP блокирует WASM — `EvalError: unsafe-eval`

**Симптом:** Чёрный/пустой экран, в консоли `Refused to evaluate a string as JavaScript`.

**Причина:** Dioxus 0.6 генерирует JS, который использует `new Function()` для динамического eval. CSP директива `'wasm-unsafe-eval'` разрешает eval **только внутри WASM**, но не `new Function()` в JS-шиме.

**Решение:** В `main.rs` добавить `'unsafe-eval'` в `script-src`:
```rust
"script-src 'self' 'unsafe-inline' 'unsafe-eval' 'wasm-unsafe-eval';"
```

**Урок:** `'wasm-unsafe-eval' ≠ 'unsafe-eval'`. Для Dioxus нужны оба.

---

### 2. Admin auth fallback — initData есть, но user не в admin_ids

**Симптом:** Пользователь в Telegram WebApp, но видит "Доступ закрыт", хотя знает пароль.

**Причина:** `check_admin_access` сначала проверял initData, видел что user не в `admin_ids`, и **сразу возвращал** `is_admin: false`, не давая fallback на пароль.

**Решение:** Если initData валиден, но user не в `admin_ids`, **не возвращать** `false`, а "проваливаться" (fall through) к проверке `X-Admin-Token`:
```rust
if is_admin {
    return Ok(Json(json!({ "is_admin": true, "telegram_id": user.id })));
}
// FALL THROUGH to password check instead of returning false
```

**Урок:** Fallback должен быть единым — initData ИЛИ пароль. Нельзя возвращать отказ до проверки второго метода.

---

### 3. `X-Admin-Token` не передавался в PUT/POST запросах

**Симптом:** Сохранение в админке молча не работает, 401 Unauthorized.

**Причина:** После ввода пароля `admin_token()` читал `wwb_admin_token` из localStorage, но 31 запрос (PUT/POST/DELETE) в `admin_screen.rs` не добавляли `.header("X-Admin-Token", admin_token())`.

**Решение:** Добавить `X-Admin-Token` header ко **всем** защищённым запросам:
```rust
.header("X-Telegram-Init-Data", init_data.read().clone())
.header("X-Admin-Token", admin_token())
.header("X-Admin-Telegram-Id", telegram_id.to_string())
```

**Урок:** Если есть fallback auth, он должен быть везде. Проверяй ВСЕ HTTP-запросы в файле.

---

### 4. `on_saved` вызывался до ответа сервера

**Симптом:** Карточка редактирования закрывалась, но изменения не сохранялись.

**Причина:** `on_saved.call(())` вызывался сразу после `send().await`, не дожидаясь `status().is_success()`.

**Решение:** Переместить `on_saved` внутрь `if success`:
```rust
let success = match res { Ok(r) => r.status().is_success(), Err(_) => false };
if success {
    on_saved.call(());
    status.set("✅ Сохранено".into());
} else {
    status.set("❌ Не сохранено".into());
}
```

**Урок:** Никогда не закрывай UI до подтверждения от сервера. Оптимистичный UI — только для отображения, не для навигации.

---

### 5. Dioxus 0.6 Signal reactivity — child не может обновить parent Signal

**Симптом:** Поле ввода в компоненте-ребёнке не обновляет значение в родителе.

**Причина:** В Dioxus 0.6 `Signal`, переданный как prop в `#[component]`, нельзя надёжно обновлять из `spawn(async move)` внутри child.

**Решение:** Передавать `String` + `EventHandler<String>` вместо `Signal`:
```rust
#[component]
fn VideoUpload(video_url: String, on_change: EventHandler<String>) -> Element {
    // child вызывает on_change.call(new_url)
}
// parent хранит Signal и обновляет его в коллбеке
```

**Урок:** В Dioxus 0.6: родитель владеет Signal, ребёнок шлёт события. Не передавай `Signal` как prop для мутаций из async.

---

### 6. `use_telegram_id()` возвращает 0 вне Telegram WebApp

**Симптом:** В браузере (не WebApp) `tg: 0`, `ID: 0`, `check_admin` шлёт `telegram_id=0`.

**Причина:** `use_telegram_id()` читает `window.Telegram.WebApp.initDataUnsafe.user.id`. В обычном браузере Telegram WebApp не инициализирован — возвращает `None` → `unwrap_or(0)`.

**Решение:** Добавить fallback-хук `use_telegram_id_or_admin()`:
1. Сначала пытается `use_telegram_id()`
2. Если None — читает `wwb_admin_telegram_id` из `localStorage`
3. `AccessDeniedScreen` теперь спрашивает ID при логине по паролю
4. После успешного логина сохраняет ID в `localStorage`

**Урок:** Не предполагай, что Mini App всегда открыта в Telegram. Админка должна работать и в обычном браузере.

---

### 7. Кэширование WASM — обновления не применяются

**Симптом:** После деплоя новый код не работает, старые баги остаются.

**Причина:** Telegram Mini App (и браузер) агрессивно кэширует WASM/JS. Railway отдаёт `Cache-Control: no-store`, но это не помогает для assets с хэшем в имени, если HTML закэширован.

**Решение:** После каждого обновления WASM **полностью закрыть** Mini App (смахнуть из recent apps) и открыть заново. В браузере — Hard Refresh (Cmd+Shift+R).

**Урок:** Никогда не тестируй WASM-обновления через обычный F5. Только полный рестарт.

---

### 8. `js_escape` — компиляция падает на `s.replace('\', ...)`

**Симптом:** `cargo check` падает с ошибкой парсинга на строке `s.replace('\', ...)`.

**Причина:** Rust `char` литерал `\` — это escape для обратного слэша. Нельзя написать `\` в одинарных кавычках как один символ.

**Решение:**
```rust
// НЕПРАВИЛЬНО: s.replace('\', "\\") — не компилируется
// ПРАВИЛЬНО:
s.replace('\\', "\\\\")
```

**Урок:** В Rust char `\` пишется как `'\\'`. Всегда компилируй после правок в string-escape функциях.

---

### 9. Сборка фризится — `.cargo-lock` deadlock

**Симптом:** `cargo build` или `trunk build` висит бесконечно.

**Причина:** Процесс cargo держит `.cargo-lock` в target, следующий запуск блокируется.

**Решение:**
```bash
pkill cargo; rm -f target/.cargo-lock; rm -rf target/tmp
```

**Урок:** Если сборка зависла >2 минуты — убивай процессы и чисти lock.

---

### 10. Railway CLI недоступен — deploy только через GitHub

**Симптом:** `railway up` таймаутится на `backboard.railway.com`.

**Причина:** Railway CLI заблокирован в текущей сети.

**Решение:** Push в main → Railway автодеплой. Никакой CLI не нужен.

**Урок:** Не трать время на CLI. Git push = deploy.

---

### 11. Пустой/чёрный экран в Mini App — редирект `?v=4` ломал первый рендер

**Симптом:** Белый/пустой экран в Telegram (чаще macOS Telegram / iOS WKWebView). Диагностика: `Blank screen detected · no [WASM] steps logged · Steps reached: none`, при этом `Telegram.WebApp` и `initData` присутствуют. Не выполнился даже Step 1 в `lib.rs::run()`.

**Причина:** SPA-handler в `main.rs` на первый запрос без `v=4` отдавал `303 Redirect` на `<path>?v=4` (хак кэш-бастинга). Внутри WebView редирект теряет URL-фрагмент `#tgWebAppData=…` и срывает начальный кадр — итоговый документ загружается так, что WASM вообще не стартует.

**Решение:** SPA-handler теперь отдаёт `index.html` НАПРЯМУЮ (без редиректа) с `Cache-Control: no-store`. Кэш-бастинг уже обеспечен хешами в именах ассетов (Trunk) + `no-store` на HTML.

**Урок:** НИКОГДА не делай HTTP-редирект на начальной загрузке Mini App — редирект теряет `#tgWebAppData`. Кэш бьётся хешами файлов и `no-store`, а не редиректом.

---

### 12. Картинок нет в Mini App после переезда на VPS — папка `assets/` пуста

**Симптом:** В боте `@WoodySelectBot` Mini App открывается, но товарные картинки, игровые спрайты и 멤버-карточки не отображаются (белые квадраты / пустые карточки). Прямой `curl` на `/assets/*.webp` может показывать 200, а в TMA картинок нет.

**Причина:** Сервер на VPS (`130.17.9.230`, Fornex) раздаёт статику из `/opt/woody-weed-bot/assets/` (`ServeDir::new("assets")` в `main.rs`). База данных хранит ссылки на картинки как относительные пути `/assets/Super-Boof.webp`, `/assets/Black-Mamba.webp` и т.п. При переносе на новый хост папка `assets/` не скопировалась — была пуста (0 файлов). Локально в гите файлы отслеживаются (`git ls-files assets/` = 139 файлов), но в рабочей дереве были удалены (`git status` показывает ` D`).

**Диагностика (выполнять в этом порядке):**
1. `ls /opt/woody-weed-bot/assets/ | wc -l` — на VPS должно быть 97+ файлов. Если 0 — картинок нет физически.
2. `curl -s -o /dev/null -w "%{http_code}" http://127.0.0.1:8081/assets/Super-Boof.webp?v=2` — должно быть `200`.
3. Открыть `https://<WEB_APP_URL>/menu` в Browser OS neo и сделать snapshot — в дереве доступности должны быть элементы `image "BANANA FRITTER"`, `image "SUPER BOOF"` и т.д.
4. `systemctl status woody-weed-bot.service` — сервис должен быть `active`.

**Решение:**
```bash
# Локально: восстановить assets из гита
cd /Users/playra/woody-weed-bot
git restore assets/
ls assets/ | wc -l   # должно быть 97+

# Скопировать на VPS
rsync -av --delete assets/ givel-vps:/opt/woody-weed-bot/assets/
ssh givel-vps "ls /opt/woody-weed-bot/assets/ | wc -l"

# Перезапустить сервис
ssh givel-vps "systemctl restart woody-weed-bot.service && systemctl is-active woody-weed-bot.service"
```

**Кэш Telegram WebApp:** После восстановления картинок Mini App может по-прежнему их не показывать из-за агрессивного кэша Telegram (см. урок №7). Пользователю нужно **полностью закрыть Mini App** (смахнуть из recent apps) и открыть заново, либо очистить кэш Telegram.

**Урок:** `assets/` — не dev-скрач, а обязательная часть продакшена. При переезде на новый хост синхронизировать `assets/` вместе с репозиторием. trycloudflare (`WEB_APP_URL`) — временный туннель, его URL меняется; для продакшена нужен постоянный домен.

---

## 🧬 Spec-first pricing (t27 пилот, 2026-11-03)

Расчёт корзинных сумм — **одна исполняемая спецификация** на ~/t27:

- **Спека-источник истины:** `~/t27/specs/woody/woody_pricing.t27` — `line_total`, `apply_pct_discount`, `subtotals_match`, `strain_only_mismatch` + 13 тестов (`t27c test` = 13/13).
- **Генерация:** `t27c gen-rust specs/woody/woody_pricing.t27 > src/api/gen_pricing.rs` (не редактировать руками!).
- **Интеграция:** `src/api/orders.rs::check_strain_subtotal` вызывает `api::gen_pricing::{line_total, strain_only_mismatch}` вместо ручной арифметики.
- **Seal-gate (воспроизводимость):** `t27c seal --verify specs/woody/woody_pricing.t27` → все хэши (zig/verilog/c/rust) MATCH, файл `.trinity/seals/woody_WoodyPricing.json`. Если хэши разошлись — генерат или спека менялись незаметно: deploy стоп.
- **Важно:** gen-rust эмитит только декларации — тесты выполняются `t27c test` (Zig/Verilog-выходы), генерат не читать как «verified».
- **Честная граница:** это качество/надёжность (spec = документация = тесты = код), НЕ ускорение рантайма — узкое место бота сеть/IO.

Чеклист изменения прайсинга: править `woody_pricing.t27` → `t27c test` (13/13) → `gen-rust` → `src/api/gen_pricing.rs` → `cargo test --lib -- api::orders` → `seal --save` → деплой.

---

## Чеклист перед деплоем

- [ ] `cargo check --features backend` проходит
- [ ] `cargo check --target wasm32-unknown-unknown` проходит
- [ ] `trunk build --release` проходит
- [ ] Все HTTP-запросы в `admin_screen.rs` имеют `.header("X-Admin-Token", admin_token())`
- [ ] CSP содержит `'unsafe-eval'`
- [ ] `check_admin_access` не возвращает `false` раньше fallback
- [ ] `on_saved` вызывается только внутри `if success`
- [ ] `use_telegram_id_or_admin` используется вместо `use_telegram_id` в админке
- [ ] После rsync-деплоя `dist/` на `givel-vps:/opt/good-time-agency/dist/` (push в git деплой НЕ запускает — remote нет): сообщить пользователю про полный рестарт Mini App
- [ ] SPA-маршруты отдают `index.html` напрямую (без `303`-редиректа на `?v=4`)

## ⚠️ Чекпоинты и сводки не autorзуют действия без явного GO (hard rule, 2026-12-26)

Чекпоинт, сводка сессии или любое другое автоматическое сообщение — это **только контекст**, а не разрешение на действие. Без явного GO в текущем сообщении пользователя запрещено:

- пушить в `main` (только через PR и ревью);
- запускать деплой (`ops/deploy-dist.sh`, rsync на VPS, перезапуск сервисов);
- применять миграции или менять их нумерацию;
- менять пароли БД или role-пароли в `.env`;
- пересобирать и заменять бинарник на VPS;
- создавать/закрывать PR без явного одобрения.

GO выдаётся только владельцем в текущем сообщении. «Сессия уже всё сделала» — не является GO.

## Дисковая гигиена: переносить на fornex (symbiotic-team2) перед удалением

Никогда не удалять файл или каталог, который нельзя восстановить, не перенеся его сначала на fornex (`ssh symbiotic-team2`), папка `~/agent-files/<имя-агента или репо>/`. w3070 не принимающий — его файловая система read-only (в ремонте).

- Архивировать `tar -czf` (или rsync). Секреты переносить на VPS только зашифрованными через `age`/`sops`, права `chmod 600`, в Git в открытом виде не класть. Источник правды — Keychain / менеджер паролей. Свои ключи для каждого агента там, где возможно, а не один общий на всех.
- На сервере проверить `df -h` перед загрузкой; загружать только если после копии остаётся минимум 10 GiB свободного места. Общий объём `~/agent-files/` на сервере ограничен 100 GiB; архивы старше 30 дней подлежат очистке.
- Считать `shasum -a 256` (macOS) / `sha256sum` (Linux) локально и на сервере после загрузки; удалять локальную копию только при совпадении хешей.
- Не архивировать пересоздаваемые кэши и сборки (DerivedData, npm/pnpm/cargo кэши). `node_modules` — не переносить, удалять с неактивного checkout'а на месте только после проверки, что `git status` чист и `git log origin/HEAD..HEAD` пуст (всё запушено).
- Итоговые `.bit` (битстримы FPGA) не считать кэшем: хранить хеш и копию на сервере, удалять локально только после проверки.
- Для больших и необратимых удалений (≥ 1 GiB, например история сессий Claude) запрашивать явное подтверждение у владельца перед удалением. В ожидании ответа агент продолжает другие задачи, а не простаивает.

## Own language first

When this project publishes something about itself, it publishes in **this
project's own language and format** -- not translated into somebody else's.

Owner's rule, 2026-09-20: stop writing in other people's languages, we have our
own.

This bites on any file whose only reason to exist is that an outside tool
expects that shape: `llms.txt`, `agents.json`, `ai.txt`, `.well-known/*.json`,
A2A agent cards, `ai-plugin` manifests, OpenAPI stubs, JSON-LD blocks, a README
that restates a spec. The reflex is to write four of them in four foreign
formats, and the reflex is wrong: a project whose claim is "here is a language
worth writing" and which then describes itself in three of other people's
formats has published three documents that are not true of it.

**The move:** find the address the outside world already fetches, then serve our
own language at it. `/llms.txt` at t27.ai **is** a t27 module -- `llms.txt`
requires nothing but text, and every prose line of a `.t27` file is a `;`
comment, so it stays readable to anything that cannot compile it.

**Three qualifications, so the rule stays honest:**

- A format a resolver genuinely parses -- a sitemap, `package.json`, a lockfile
  -- is machinery, not a description. **Generate** it from our own source; never
  hand-write it into a second home for the truth.
- Code against someone else's API uses their types. Prose for a human who has
  never heard of the project uses that human's language.
- If a format demands a claim we cannot back, **publish nothing**. An A2A card
  with no A2A server behind it is a false claim, and a missing file is more
  honest than a lying one.

The test: *is this file the project speaking about itself?* If yes, it speaks
our language. If it is plumbing, it speaks the plumbing's.

**Worked example, compiler-checked rather than asserted:** in `gHashTag/trinity`,
`apps/website/public/t27/files/specs/catalog/onboarding.t27` generates
`/llms.txt` and `/agents.t27` byte-identically, gated in CI as
`check:onboarding`. The generator evaluates the spec's own `test` blocks --
`typecheck.ok` stays true for `assert 1 > 2`, so a compiler saying "this parses"
is not a compiler saying "this is true" -- and re-compiles the rendered document
before writing it.

**The full rule lives in exactly one place: the `own-language-first` skill**
(`~/.claude/skills/own-language-first/SKILL.md`). It carries the consent gate for
documents addressed to other people's agents, the six negative controls, and the
`;`-alone-on-a-line trap that silently discards a `module` declaration. This
section is a pointer, not a copy -- the recorded defect in this codebase family
is the hand-copied rule that only two of its three homes knew about.

---

## 🚨 Deploy-уведомления: КОНКРЕТНО что изменилось и что тестировать (hard rule, 2026-12-14)

Урок инцидента: админам приходил generic «🚀 Новый деплой · новый деплой · Проверьте раздел» — без единой конкретики, а следом падал 502 на `/api/share/prepare`, и по сообщению было невозможно понять, что сломалось и что проверять. Так больше нельзя.

**Запрещено:** отправлять деплой-уведомление без (1) конкретного заголовка изменения, (2) списка «Что изменено» из `git log <prev-deployed>..HEAD`, (3) чеклиста «Что тестировать» по изменённым путям. `src/notify.rs` это enforce-ит в коде: `render_deploy_text` **отказывает** (REFUSED, в лог — ERROR, админам ничего не уходит) пустому/generic subject (`новый деплой`/`new deploy`), пустому списку изменений и отсутствию тест-чеклиста.

**Авто-нотификация при старте прода** (`notify_deploy`, main.rs boot):
- Источники по приоритету на поле: env `DEPLOY_SUBJECT` / `DEPLOY_CHANGED` / `DEPLOY_TESTS` (ставит деплоер на этот рестарт), иначе структурированный коммит-месседж Railway (строка 1 — subject; секции «Что изменено:» / «Что тестировать:»).
- `DEPLOY_CHANGED`/`DEPLOY_TESTS` — разделитель `;` или новая строка.
- **DEPLOY_* одноразовые:** после успешного рестарта удалить их из окружения/`.env`. Маркер `.deploy-notified` — FNV-хэш содержимого (subject+changed+tests): защищает от дубля на crash-restart и от повторной отправки висящих в env старых DEPLOY_* даже после пересборки (ключ не зависит от BUILD_VERSION), но висящие в env значения всё равно запрещены и удаляются после рестарта. Маркер пишется **только при sent>0**: если ни один админ не получил сообщение (`sent=0`, например мёртвый токен бота) — это ERROR в логе, маркера нет, следующий старт с теми же DEPLOY_* повторит попытку.
- VPS-деплой без DEPLOY_* → в логе будет `REFUSED … generic deploy ping refused`, админам тишина: это сигнал деплоеру, а не норма.

**Ручной эндпоинт** `POST /api/admin/notify-deploy`: `note` обязан быть структурированным (subject + обе секции), иначе **400 REFUSED**, сообщение не отправляется.

**Маппинг «путь → что тестировать» (минимум):**
- `src/api/*` — конкретный роут из изменения: метод+путь и ожидаемый ответ
- `src/bot/*` — команда/флоу бота (`/start ref…`, callback), что должно прилететь юзеру/админу
- `src/db/*`, `migrations/*` — миграция применена + счётчики/строки в БД до/после
- `trios/deeplink.rs`, `trios/referrals.rs` — payload'и из юнит-тестов + живой переход по сгенерированной ссылке
- прайсинг (`woody_pricing.t27`) — seal MATCH по чеклисту ниже

**Пример правильного деплоя referral-фикса:**
`DEPLOY_SUBJECT=referral: invite cards via prepared messages`
`DEPLOY_CHANGED=src/api/share.rs: код приглашения из БД по авторизованному юзеру; src/notify.rs: structured deploy text`
`DEPLOY_TESTS=POST /api/share/prepare kind=invite -> 200 prepared_message_id; новый юзер по ссылке -> referral_events source=telegram_start pending`
