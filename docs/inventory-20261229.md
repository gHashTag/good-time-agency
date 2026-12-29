# Good Time Agency — feature inventory (old app)

- Repo: `/Users/playra/good-time-agency` · branch `wip/2026-12-18` · inventory date **2026-12-29**
- Stack: Rust + Dioxus 0.6 (WASM SPA) + Axum backend + SeaORM/Postgres; server binary `good-time-agency-server` (`--features backend`), frontend built by `trunk`.
- How this was built: `src/ui/routes.rs` Route enum + route handlers, `src/ui/screens/mod.rs` screen registry, `src/ui/components/bottom_nav.rs`, `src/api/mod.rs` (`/api` nest + `.merge()` of every API module), every `.route(...)` registration in `src/api/*.rs`, `src/main.rs`, `src/unified/`, plus brand configs. Counts are computed, not eyeballed.

## 1. Headline counts

| Item | Count | Detail |
|---|---|---|
| Dioxus routes (Route enum) | 32 | 22 render a live screen, 10 render the agency-home shadow (legacy product routes) |
| Screen files | 33 | 32 in `src/ui/screens/` + 1 orphan `src/ui/givel/object_detail_screen.rs`; 21 live-routed, 11 compiled-but-dead, 1 never compiled |
| Tabs | 22 | 6 bottom-nav tabs + 16 admin-console tabs |
| HTTP endpoints | 198 | 181 live (Axum), 17 dead (unwired modules: `src/api/chat.rs`, `src/unified/`) |
| Brand / whitelabel configs | 9 | incl. empty `whitelabel_brands/`; no 'leela' skin in this repo |
| `src/main.rs` SPA fallback GETs inside the endpoint count | 22 | `index.html` served per deep link (`/menu`, `/sets`, `/quest`, `/treasure-hunt`, …) + `/version.txt` |

**Tours-first rule:** every tours/services/events/quests/transport row is listed before commerce/loyalty/game rows in each table (`tours_first: true`).

## 2. Tours / экскурсии / туры (listed FIRST)

| Feature | EN | RU | Kind | Source | Live |
|---|---|---|---|---|---|
| `/services` | Services | Услуги | route | `src/ui/routes.rs` | yes |
| `/transport` | Transport services | Транспортные услуги | route | `src/ui/routes.rs` | no (shadowed) |
| `/application` | Service application | Заявка на услугу | route | `src/ui/routes.rs` | no (shadowed) |
| `/events` | Events / tours | Мероприятия / экскурсии | route | `src/ui/routes.rs` | yes |
| `/events/:id` | Event / tour detail | Детали мероприятия | route | `src/ui/routes.rs` | yes |
| `/my-bookings` | My bookings | Мои бронирования | route | `src/ui/routes.rs` | yes |
| `/quests` | Quests / island tours | Квесты по острову | route | `src/ui/routes.rs` | yes |
| `/calendar` | Calendar of events | Календарь мероприятий | route | `src/ui/routes.rs` | yes |
| `/secret-events` | Secret events | Секретные мероприятия | route | `src/ui/routes.rs` | yes |
| `/about-agency` | About agency / contact | Об агентстве / Связаться с нами | route | `src/ui/routes.rs` | yes |
| `Quests` | Quests | Квесты | tab | `src/ui/components/bottom_nav.rs` | yes |
| `Calendar of Events` | Calendar of Events | Календарь мероприятий | tab | `src/ui/components/bottom_nav.rs` | yes |
| `Secret Events` | Secret Events | Секретные мероприятия | tab | `src/ui/components/bottom_nav.rs` | yes |
| `Services` | Services | Услуги | tab | `src/ui/components/bottom_nav.rs` | yes |
| `My Bookings` | My Bookings | Мои бронирования | tab | `src/ui/components/bottom_nav.rs` | yes |
| `About Agency / Contact` | About Agency / Contact | Об агентстве / Связаться с нами | tab | `src/ui/components/bottom_nav.rs` | yes |
| `GET /api/events` | Event/tour list | Список мероприятий | api | `src/api/events.rs` | yes |
| `GET /api/events/:id` | Event/tour detail | Детали мероприятия | api | `src/api/events.rs` | yes |
| `POST /api/events/:id/book` | Book tour | Бронирование | api | `src/api/events.rs` | yes |
| `POST /api/events/:id/waitlist` | Join waitlist | Лист ожидания | api | `src/api/events.rs` | yes |
| `GET /api/quests` | Quest/tour list | Квесты | api | `src/api/quests.rs` | yes |
| `POST /api/quests/:id/book` | Book quest tour | Бронирование квеста | api | `src/api/quests.rs` | yes |
| `GET /api/partners` | Services + partners | Услуги и партнёры | api | `src/api/partners.rs` | yes |

Tours rows, detail:

- **`/services`** — Public tab: own services on Phangan + partners, data from config/partners.json (same file as GET /api/partners)
- **`/transport`** — Route live but shadowed: TURBOTBOT transport screen (driver/transfer/delivery) stays compiled, not reachable
- **`/application`** — Route live but shadowed: TURBOTBOT concierge application form stays compiled, not reachable
- **`/events`** — Tour & event listing (Woody Weedpecker and other venues), month chips, booking CTA
- **`/events/:id`** — Single event page: photos, share text, booking + waitlist
- **`/my-bookings`** — Booked events + quest bookings, cancel, organizer-approval status
- **`/quests`** — Public quest/tour tab: kvadry, secret beaches, treasure hunt
- **`/calendar`** — Month calendar of all tours/events
- **`/secret-events`** — Closed villa parties, bot members only, organizer confirmation required
- **`/about-agency`** — Agency description, contacts, partner block
- **`Quests`** — Bottom nav item → Route::Quests (labels from src/locales.rs)
- **`Calendar of Events`** — Bottom nav item → Route::Calendar (labels from src/locales.rs)
- **`Secret Events`** — Bottom nav item → Route::SecretEvents (labels from src/locales.rs)
- **`Services`** — Bottom nav item → Route::Services (labels from src/locales.rs)
- **`My Bookings`** — Bottom nav item → Route::MyBookings (labels from src/locales.rs)
- **`About Agency / Contact`** — Bottom nav item → Route::AboutAgency (labels from src/locales.rs)
- **`GET /api/events`** — Tour/event listing feeding Events + Calendar tabs
- **`GET /api/events/:id`** — Single tour payload for EventDetail
- **`POST /api/events/:id/book`** — Booking creation with organizer approval
- **`POST /api/events/:id/waitlist`** — Waitlist join when tour is full
- **`GET /api/quests`** — Public quest/tour listing
- **`POST /api/quests/:id/book`** — Quest booking with seats/duration
- **`GET /api/partners`** — Serves config/partners.json to the Services tab

## 3. Routes (Dioxus `Route` enum, src/ui/routes.rs)

| # | Path | Route variant | EN label | RU label | Rendered screen | Live in router | tours |
|---|---|---|---|---|---|---|---|
| 1 | `/services` | `Services` | Services | Услуги | `ServicesScreen` | yes | yes |
| 2 | `/events` | `Events` | Events / tours | Мероприятия / экскурсии | `EventsScreen` | yes | yes |
| 3 | `/events/:id` | `EventDetail` | Event / tour detail | Детали мероприятия | `EventDetailScreen` | yes | yes |
| 4 | `/my-bookings` | `MyBookings` | My bookings | Мои бронирования | `MyBookingsScreen` | yes | yes |
| 5 | `/quests` | `Quests` | Quests / island tours | Квесты по острову | `QuestsScreen` | yes | yes |
| 6 | `/calendar` | `Calendar` | Calendar of events | Календарь мероприятий | `CalendarScreen` | yes | yes |
| 7 | `/secret-events` | `SecretEvents` | Secret events | Секретные мероприятия | `SecretEventsScreen` | yes | yes |
| 8 | `/about-agency` | `AboutAgency` | About agency / contact | Об агентстве / Связаться с нами | `AboutAgencyScreen` | yes | yes |
| 9 | `/transport` | `Transport` | Transport services | Транспортные услуги | `AgencyHomeScreen (shadow)` | NO — shadow | yes |
| 10 | `/application` | `Application` | Service application | Заявка на услугу | `AgencyHomeScreen (shadow)` | NO — shadow | yes |
| 11 | `/` | `Home` | Agency home | Главная агентства | `AgencyHomeScreen` | yes | no |
| 12 | `/catalog` | `Catalog` | Catalog (legacy products) | Каталог (легаси товары) | `AgencyHomeScreen (shadow)` | NO — shadow | no |
| 13 | `/menu` | `Menu` | Menu (legacy products) | Меню (легаси) | `AgencyHomeScreen (shadow)` | NO — shadow | no |
| 14 | `/sets` | `Sets` | Sets (legacy products) | Сеты (легаси) | `AgencyHomeScreen (shadow)` | NO — shadow | no |
| 15 | `/sommelier` | `Sommelier` | Sommelier (legacy products) | Сомелье (легаси) | `AgencyHomeScreen (shadow)` | NO — shadow | no |
| 16 | `/accessories` | `Accessories` | Accessories (legacy products) | Аксессуары (легаси) | `AgencyHomeScreen (shadow)` | NO — shadow | no |
| 17 | `/tea` | `Tea` | Tea (legacy products) | Чай (легаси) | `AgencyHomeScreen (shadow)` | NO — shadow | no |
| 18 | `/cart` | `Cart` | Cart (legacy shop) | Корзина (легаси) | `AgencyHomeScreen (shadow)` | NO — shadow | no |
| 19 | `/checkout` | `Checkout` | Checkout (legacy shop) | Оформление (легаси) | `AgencyHomeScreen (shadow)` | NO — shadow | no |
| 20 | `/success/:id` | `Success` | Order success | Заказ оформлен | `SuccessScreen` | yes | no |
| 21 | `/orders` | `Orders` | My orders | Мои заказы | `OrdersScreen` | yes | no |
| 22 | `/orders/:id` | `OrderDetail` | Order detail | Детали заказа | `OrderDetailScreen` | yes | no |
| 23 | `/profile` | `Profile` | Profile | Профиль | `ProfileScreen (Givel)` | yes | no |
| 24 | `/agency/quests` | `ProfileQuests` | Agency quests (player) | Квесты (истории по шагам) | `ProfileQuestsScreen` | yes | no |
| 25 | `/agency/quests/:id` | `ProfileQuestEntry` | Agency quest deep link | Квест по прямой ссылке | `ProfileQuestsScreen(preselect)` | yes | no |
| 26 | `/garden` | `Garden` | Garden game | Сад | `GardenScreen` | yes | no |
| 27 | `/game` | `Game` | Shop game | Игровой автомат (магазин) | `GameScreen` | yes | no |
| 28 | `/skate` | `Skate` | Skate 3D | Скейт (3D) | `SkateScreen` | yes | no |
| 29 | `/referrals` | `Referrals` | Referrals | Рефералы | `ReferralsScreen` | yes | no |
| 30 | `/tech-tree` | `TechTree` | Tech tree | Древо технологий | `TechTreeScreen` | yes | no |
| 31 | `/admin` | `Admin` | Admin console | Админка | `AdminScreen` | yes | no |
| 32 | `/:..route` | `NotFound` | 404 | Страница не найдена | `NotFound (inline)` | yes | no |

Descriptions:

- `/services` (Services) — Public tab: own services on Phangan + partners, data from config/partners.json (same file as GET /api/partners)
- `/events` (Events) — Tour & event listing (Woody Weedpecker and other venues), month chips, booking CTA
- `/events/:id` (EventDetail) — Single event page: photos, share text, booking + waitlist
- `/my-bookings` (MyBookings) — Booked events + quest bookings, cancel, organizer-approval status
- `/quests` (Quests) — Public quest/tour tab: kvadry, secret beaches, treasure hunt
- `/calendar` (Calendar) — Month calendar of all tours/events
- `/secret-events` (SecretEvents) — Closed villa parties, bot members only, organizer confirmation required
- `/about-agency` (AboutAgency) — Agency description, contacts, partner block
- `/transport` (Transport) — Route live but shadowed: TURBOTBOT transport screen (driver/transfer/delivery) stays compiled, not reachable
- `/application` (Application) — Route live but shadowed: TURBOTBOT concierge application form stays compiled, not reachable
- `/` (Home) — Landing: 5 tour tiles (Quests / Calendar / Secret events / My bookings / About) + next-events strip; logo-tap secret opens Admin
- `/catalog` (Catalog) — Route live but shadowed: renders agency home; Woody product CatalogScreen no longer reachable
- `/menu` (Menu) — Route live but shadowed: legacy Woody menu screen not reachable
- `/sets` (Sets) — Route live but shadowed: legacy sets screen not reachable
- `/sommelier` (Sommelier) — Route live but shadowed: legacy sommelier screen not reachable
- `/accessories` (Accessories) — Route live but shadowed: legacy accessories screen not reachable
- `/tea` (Tea) — Route live but shadowed: legacy tea screen not reachable
- `/cart` (Cart) — Route live but shadowed: legacy cart screen not reachable
- `/checkout` (Checkout) — Route live but shadowed: legacy checkout screen not reachable
- `/success/:id` (Success) — Post-order confirmation page with order id
- `/orders` (Orders) — Order history list
- `/orders/:id` (OrderDetail) — Single order: status stepper, PromptPay QR, cancel
- `/profile` (Profile) — Givel-flavoured profile: loyalty, stars, garden/referral summary
- `/agency/quests` (ProfileQuests) — Player quest progress: active/completed stage-by-stage stories
- `/agency/quests/:id` (ProfileQuestEntry) — Deep link from bot startapp=quest_{id} / home badge: preselects that quest dialog
- `/garden` (Garden) — Daily-planting loyalty game: choose plant, water, streak, harvest, rewards, leaderboard
- `/game` (Game) — In-browser mini game backed by src/ui/game/shop_game.rs (tables, combos, upgrades)
- `/skate` (Skate) — three.js canvas game, loads its own payload (no LazyScreen shell)
- `/referrals` (Referrals) — Invite link, invitees, milestones, leaderboard
- `/tech-tree` (TechTree) — Progression tree of completable nodes + achievements
- `/admin` (Admin) — Password+Telegram-ID login, 16 internal tabs (see tab table)
- `/:..route` (NotFound) — Fallback route for unknown paths

## 4. Screens (src/ui/screens/ + orphan)

| # | File | Component | Label (EN / RU) | Kind | Live | tours |
|---|---|---|---|---|---|---|
| 1 | `about_agency_screen.rs` | `AboutAgencyScreen` | Об агентстве | screen | yes | yes |
| 2 | `application_screen.rs` | `ApplicationScreen` | Заявка (TURBOTBOT) | screen | dead code | yes |
| 3 | `calendar_screen.rs` | `CalendarScreen` | Календарь мероприятий | screen | yes | yes |
| 4 | `events_screen.rs` | `EventsScreen + EventDetailScreen + MyBookingsScreen` | Мероприятия / Детали / Мои бронирования | screen | yes | yes |
| 5 | `quests_screen.rs` | `QuestsScreen` | Квесты по острову | screen | yes | yes |
| 6 | `secret_events_screen.rs` | `SecretEventsScreen` | Секретные мероприятия | screen | yes | yes |
| 7 | `services_screen.rs` | `ServicesScreen` | Услуги | screen | yes | yes |
| 8 | `transport_screen.rs` | `TransportScreen` | Транспортные услуги (TURBOTBOT) | screen | dead code | yes |
| 9 | `accessories_screen.rs` | `AccessoriesScreen` | Аксессуары | screen | dead code | no |
| 10 | `admin_ops_screen.rs` | `OpsTab` | Ops (system health/audit/media) | screen | yes | no |
| 11 | `admin_screen.rs` | `AdminScreen` | Вход в админку | screen | yes | no |
| 12 | `cart_screen.rs` | `CartScreen` | Корзина | screen | dead code | no |
| 13 | `catalog_screen.rs` | `CatalogScreen` | Каталог | screen | dead code | no |
| 14 | `checkout_screen.rs` | `CheckoutScreen` | Оформление заказа | screen | dead code | no |
| 15 | `game_screen.rs` | `GameScreen` | Игра | screen | yes | no |
| 16 | `garden_screen.rs` | `GardenScreen` | Сад | screen | yes | no |
| 17 | `home_agency_screen.rs` | `AgencyHomeScreen` | Главная агентства | screen | yes | no |
| 18 | `home_screen.rs` | `HomeScreen` | Главная (легаси Woedy/Shop) | screen | dead code | no |
| 19 | `menu_screen.rs` | `MenuScreen` | Меню | screen | dead code | no |
| 20 | `order_detail_screen.rs` | `OrderDetailScreen` | Детали заказа | screen | yes | no |
| 21 | `orders_screen.rs` | `OrdersScreen` | Мои заказы | screen | yes | no |
| 22 | `profile_quests_admin.rs` | `ProfileQuestsAdmin` | Квесты (админ) | screen | yes | no |
| 23 | `profile_quests_screen.rs` | `ProfileQuestsScreen` | Квесты (игрок) | screen | yes | no |
| 24 | `profile_screen.rs` | `ProfileScreen` | Профиль (Givel) | screen | yes | no |
| 25 | `quests_admin.rs` | `QuestsAdmin` | Квесты GTA (админ) | screen | yes | no |
| 26 | `referrals_screen.rs` | `ReferralsScreen` | Рефералы | screen | yes | no |
| 27 | `sets_screen.rs` | `SetsScreen` | Сеты | screen | dead code | no |
| 28 | `skate_screen.rs` | `SkateScreen` | Скейт 3D | screen | yes | no |
| 29 | `sommelier_screen.rs` | `SommelierScreen` | Сомелье | screen | dead code | no |
| 30 | `success_screen.rs` | `SuccessScreen` | Заказ оформлен | screen | yes | no |
| 31 | `tea_screen.rs` | `TeaScreen` | Чай | screen | dead code | no |
| 32 | `tech_tree_screen.rs` | `TechTreeScreen` | Древо технологий | screen | yes | no |
| 33 | `src/ui/givel/object_detail_screen.rs` | `ObjectDetailScreen` | GIVEL PHUKET объект недвижимости | screen | **dead — module not declared in src/ui/mod.rs, never compiled** | no |

Screen descriptions:

- `about_agency_screen.rs` → `AboutAgencyScreen` — Agency info + contacts + partner card (live)
- `application_screen.rs` → `ApplicationScreen` — Legacy concierge application form (compiled, unreachable)
- `calendar_screen.rs` → `CalendarScreen` — Event/tour month calendar (RU/EN/HE) (live)
- `events_screen.rs` → `EventsScreen + EventDetailScreen + MyBookingsScreen` — One file, three components: tour list, tour detail, bookings (incl. 'Мои квесты') (live)
- `quests_screen.rs` → `QuestsScreen` — Public quest/tour tab (live)
- `secret_events_screen.rs` → `SecretEventsScreen` — Closed villa parties list (live)
- `services_screen.rs` → `ServicesScreen` — Services + partners from config/partners.json (live)
- `transport_screen.rs` → `TransportScreen` — Legacy driver/transfer/delivery page (compiled, unreachable)
- `accessories_screen.rs` → `AccessoriesScreen` — Legacy product accessories grid (compiled, unreachable)
- `admin_ops_screen.rs` → `OpsTab` — Admin tab: system health, audit log, S3 media retry (live)
- `admin_screen.rs` → `AdminScreen` — Admin login + 16-tab console shell (live)
- `cart_screen.rs` → `CartScreen` — Legacy cart (compiled, unreachable)
- `catalog_screen.rs` → `CatalogScreen` — Legacy product catalog (compiled, unreachable)
- `checkout_screen.rs` → `CheckoutScreen` — Legacy checkout (delivery zones, PromptPay) (compiled, unreachable)
- `game_screen.rs` → `GameScreen` — Shop-game front end (live)
- `garden_screen.rs` → `GardenScreen` — Garden game front end (live)
- `home_agency_screen.rs` → `AgencyHomeScreen` — Current home: tour tiles + events strip (live)
- `home_screen.rs` → `HomeScreen` — Legacy shop home, superseded by AgencyHomeScreen (compiled, unreachable)
- `menu_screen.rs` → `MenuScreen` — Legacy product menu (compiled, unreachable)
- `order_detail_screen.rs` → `OrderDetailScreen` — Order status, items, QR (live)
- `orders_screen.rs` → `OrdersScreen` — Order history (live)
- `profile_quests_admin.rs` → `ProfileQuestsAdmin` — Admin tab: player quest stages CRUD (live)
- `profile_quests_screen.rs` → `ProfileQuestsScreen` — Stage-by-stage story player (live)
- `profile_screen.rs` → `ProfileScreen` — Loyalty/stars/garden/referral summary (live)
- `quests_admin.rs` → `QuestsAdmin` — Admin tab: agency quest CRUD + bookings (live)
- `referrals_screen.rs` → `ReferralsScreen` — Invite & milestones (live)
- `sets_screen.rs` → `SetsScreen` — Legacy product sets (compiled, unreachable)
- `skate_screen.rs` → `SkateScreen` — three.js game (live)
- `sommelier_screen.rs` → `SommelierScreen` — Legacy sommelier page (compiled, unreachable)
- `success_screen.rs` → `SuccessScreen` — Order success page (live)
- `tea_screen.rs` → `TeaScreen` — Legacy tea products (compiled, unreachable)
- `tech_tree_screen.rs` → `TechTreeScreen` — Node progression (live)
- `src/ui/givel/object_detail_screen.rs` → `ObjectDetailScreen` — Real-estate object detail; module NOT declared in src/ui/mod.rs → never compiled (orphan)

## 5. Tabs

| # | Tab | RU label | Kind | Source | Live |
|---|---|---|---|---|---|
| 1 | Quests | Квесты | tab | `src/ui/components/bottom_nav.rs` | yes |
| 2 | Calendar of Events | Календарь мероприятий | tab | `src/ui/components/bottom_nav.rs` | yes |
| 3 | Secret Events | Секретные мероприятия | tab | `src/ui/components/bottom_nav.rs` | yes |
| 4 | Services | Услуги | tab | `src/ui/components/bottom_nav.rs` | yes |
| 5 | My Bookings | Мои бронирования | tab | `src/ui/components/bottom_nav.rs` | yes |
| 6 | About Agency / Contact | Об агентстве / Связаться с нами | tab | `src/ui/components/bottom_nav.rs` | yes |
| 7 | Dashboard | 📊 Дашборд | tab | `src/ui/screens/admin_screen.rs` | yes |
| 8 | Ops | 🛠 Ops | tab | `src/ui/screens/admin_screen.rs` | yes |
| 9 | Orders | 📦 Заказы | tab | `src/ui/screens/admin_screen.rs` | yes |
| 10 | Strains | 🌿 Strains | tab | `src/ui/screens/admin_screen.rs` | yes |
| 11 | Accessories | ⚙️ Gear | tab | `src/ui/screens/admin_screen.rs` | yes |
| 12 | Tea | 🍵 Tea | tab | `src/ui/screens/admin_screen.rs` | yes |
| 13 | Sets | 📦 Sets | tab | `src/ui/screens/admin_screen.rs` | yes |
| 14 | AccessorySets | 🔧 Acc.Sets | tab | `src/ui/screens/admin_screen.rs` | yes |
| 15 | TeaSets | 🫖 Tea Sets | tab | `src/ui/screens/admin_screen.rs` | yes |
| 16 | ProfileQuests | 🎯 Квесты | tab | `src/ui/screens/admin_screen.rs` | yes |
| 17 | Garden | 🌱 Сад | tab | `src/ui/screens/admin_screen.rs` | yes |
| 18 | Loyalty | 💎 Лояльность | tab | `src/ui/screens/admin_screen.rs` | yes |
| 19 | Managers | 👥 Менеджеры | tab | `src/ui/screens/admin_screen.rs` | yes |
| 20 | Events | 📅 События | tab | `src/ui/screens/admin_screen.rs` | yes |
| 21 | AgencyQuests | 🧭 Квесты GTA | tab | `src/ui/screens/admin_screen.rs` | yes |
| 22 | Broadcast | 📣 Рассылка | tab | `src/ui/screens/admin_screen.rs` | yes |

- Bottom nav (6) is rendered by `src/ui/components/bottom_nav.rs`; labels come from `src/locales.rs` (`T_NAV_*`, RU block line ~231). Header (`src/ui/components/site_header.rs`) shows the header only on Home/Quests/Calendar/Events/SecretEvents/MyBookings/AboutAgency/Services; 5 rapid logo taps reveal the Admin tab.
- Admin console (`src/ui/screens/admin_screen.rs`) has 16 internal tabs (`enum Tab`); Ops/ProfileQuests/AgencyQuests mount `admin_ops_screen::OpsTab`, `profile_quests_admin::ProfileQuestsAdmin`, `quests_admin::QuestsAdmin`.

## 6. API endpoints (Axum)

Mount map: `src/api/mod.rs::router()` → `/health` + `nest("/api", api_routes())`; every module merged with `.merge(<mod>::routes())`, 2 MB body limit applied before `upload::routes()` (own 110 MB limit). `src/main.rs` adds OpenAPI (`/api-docs/openapi.json`, `utoipa` feature), `/metrics` (admin-gated), SPA fallback routes, CORS/CSP/no-cache layers.

### `events` — 11 endpoints (11 live)

Events/tours API (list, detail, book, waitlist, my bookings, admin booking management)

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| GET | `/api/admin/events` | Admin events — Events/tours API (list, detail, book, waitlist, my bookings, admin booking management) | yes | no |
| GET | `/api/admin/events/:id` | Admin event — Events/tours API (list, detail, book, waitlist, my bookings, admin booking management) | yes | no |
| GET | `/api/admin/events/:id/bookings` | Event bookings — Events/tours API (list, detail, book, waitlist, my bookings, admin booking management) | yes | no |
| PUT | `/api/admin/events/:id/bookings/:booking_id/cancel` | Booking — Events/tours API (list, detail, book, waitlist, my bookings, admin booking management) | yes | no |
| POST | `/api/admin/events/:id/bookings/send` | Event bookings — Events/tours API (list, detail, book, waitlist, my bookings, admin booking management) | yes | no |
| GET | `/api/events` | Events — Events/tours API (list, detail, book, waitlist, my bookings, admin booking management) | yes | no |
| GET | `/api/events/:id` | Event — Events/tours API (list, detail, book, waitlist, my bookings, admin booking management) | yes | no |
| POST | `/api/events/:id/book` | Event — Events/tours API (list, detail, book, waitlist, my bookings, admin booking management) | yes | no |
| POST | `/api/events/:id/waitlist` | Waitlist — Events/tours API (list, detail, book, waitlist, my bookings, admin booking management) | yes | no |
| PUT | `/api/events/bookings/:booking_id/cancel` | My booking — Events/tours API (list, detail, book, waitlist, my bookings, admin booking management) | yes | no |
| GET | `/api/events/my-bookings` | My bookings — Events/tours API (list, detail, book, waitlist, my bookings, admin booking management) | yes | no |

### `partners` — 1 endpoints (1 live)

Partner/services payload from config/partners.json (drives the Services tab)

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| GET | `/api/partners` |  — Partner/services payload from config/partners.json (drives the Services tab) | yes | no |

### `profile_quests` — 7 endpoints (7 live)

Agency quests API (player list/enter/unlock + admin CRUD of quests and stages)

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| GET | `/api/profile-quests` | For player — Agency quests API (player list/enter/unlock + admin CRUD of quests and stages) | yes | no |
| POST | `/api/profile-quests/:id/enter` | Quest — Agency quests API (player list/enter/unlock + admin CRUD of quests and stages) | yes | no |
| POST | `/api/profile-quests/:id/unlock` | Stage — Agency quests API (player list/enter/unlock + admin CRUD of quests and stages) | yes | no |
| GET | `/api/profile-quests/admin` | List — Agency quests API (player list/enter/unlock + admin CRUD of quests and stages) | yes | no |
| PUT | `/api/profile-quests/admin/:id` | Update quest — Agency quests API (player list/enter/unlock + admin CRUD of quests and stages) | yes | no |
| POST | `/api/profile-quests/admin/:id/stages` | Create stage — Agency quests API (player list/enter/unlock + admin CRUD of quests and stages) | yes | no |
| PUT | `/api/profile-quests/admin/stages/:id` | Update stage — Agency quests API (player list/enter/unlock + admin CRUD of quests and stages) | yes | no |

### `quests` — 9 endpoints (9 live)

Quest/tour API (list, detail, book, my bookings, admin CRUD + booking cancel)

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| GET | `/api/admin/quests` | Admin quests — Quest/tour API (list, detail, book, my bookings, admin CRUD + booking cancel) | yes | no |
| PUT | `/api/admin/quests/:id` | Quest — Quest/tour API (list, detail, book, my bookings, admin CRUD + booking cancel) | yes | no |
| GET | `/api/admin/quests/:id/bookings` | Quest bookings — Quest/tour API (list, detail, book, my bookings, admin CRUD + booking cancel) | yes | no |
| PUT | `/api/admin/quests/:id/bookings/:booking_id/cancel` | Quest booking — Quest/tour API (list, detail, book, my bookings, admin CRUD + booking cancel) | yes | no |
| GET | `/api/quests` | Quests — Quest/tour API (list, detail, book, my bookings, admin CRUD + booking cancel) | yes | no |
| GET | `/api/quests/:id` | Quest — Quest/tour API (list, detail, book, my bookings, admin CRUD + booking cancel) | yes | no |
| POST | `/api/quests/:id/book` | Quest — Quest/tour API (list, detail, book, my bookings, admin CRUD + booking cancel) | yes | no |
| PUT | `/api/quests/bookings/:booking_id/cancel` | My quest booking — Quest/tour API (list, detail, book, my bookings, admin CRUD + booking cancel) | yes | no |
| GET | `/api/quests/my-bookings` | My quest bookings — Quest/tour API (list, detail, book, my bookings, admin CRUD + booking cancel) | yes | no |

### `admin` — 21 endpoints (21 live)

Admin console API (users, managers, stats, reviews moderation, lab certs, broadcast, delivery zones, booking approve/reject)

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| POST | `/api/admin/broadcast` | Broadcast — Admin console API (users, managers, stats, reviews moderation, lab certs, broadcast, delivery zones, booking approve/reject) | yes | no |
| POST | `/api/admin/broadcast/test` | Broadcast test — Admin console API (users, managers, stats, reviews moderation, lab certs, broadcast, delivery zones, booking approve/reject) | yes | no |
| GET | `/api/admin/check` | Admin access — Admin console API (users, managers, stats, reviews moderation, lab certs, broadcast, delivery zones, booking approve/reject) | yes | no |
| GET | `/api/admin/data` | Stats — Admin console API (users, managers, stats, reviews moderation, lab certs, broadcast, delivery zones, booking approve/reject) | yes | no |
| GET | `/api/admin/delivery-zones` | Delivery zones admin — Admin console API (users, managers, stats, reviews moderation, lab certs, broadcast, delivery zones, booking approve/reject) | yes | no |
| PATCH | `/api/admin/delivery-zones/:id` | Delivery zone — Admin console API (users, managers, stats, reviews moderation, lab certs, broadcast, delivery zones, booking approve/reject) | yes | no |
| PUT | `/api/admin/events/:event_id/bookings/:booking_id/approve` | Booking — Admin console API (users, managers, stats, reviews moderation, lab certs, broadcast, delivery zones, booking approve/reject) | yes | no |
| PUT | `/api/admin/events/:event_id/bookings/:booking_id/reject` | Booking — Admin console API (users, managers, stats, reviews moderation, lab certs, broadcast, delivery zones, booking approve/reject) | yes | no |
| POST | `/api/admin/login` | Login — Admin console API (users, managers, stats, reviews moderation, lab certs, broadcast, delivery zones, booking approve/reject) | yes | no |
| GET | `/api/admin/managers` | Managers — Admin console API (users, managers, stats, reviews moderation, lab certs, broadcast, delivery zones, booking approve/reject) | yes | no |
| PUT | `/api/admin/managers/:telegram_id` | Manager — Admin console API (users, managers, stats, reviews moderation, lab certs, broadcast, delivery zones, booking approve/reject) | yes | no |
| GET | `/api/admin/managers/:telegram_id/stats` | Manager stats — Admin console API (users, managers, stats, reviews moderation, lab certs, broadcast, delivery zones, booking approve/reject) | yes | no |
| GET | `/api/admin/marketing-display` | Marketing display — Admin console API (users, managers, stats, reviews moderation, lab certs, broadcast, delivery zones, booking approve/reject) | yes | no |
| POST | `/api/admin/notify-deploy` | Notify deploy — Admin console API (users, managers, stats, reviews moderation, lab certs, broadcast, delivery zones, booking approve/reject) | yes | no |
| GET | `/api/admin/ping` | Ping — Admin console API (users, managers, stats, reviews moderation, lab certs, broadcast, delivery zones, booking approve/reject) | yes | no |
| GET | `/api/admin/reviews` | Reviews admin — Admin console API (users, managers, stats, reviews moderation, lab certs, broadcast, delivery zones, booking approve/reject) | yes | no |
| POST | `/api/admin/reviews/:id/moderate` | Review — Admin console API (users, managers, stats, reviews moderation, lab certs, broadcast, delivery zones, booking approve/reject) | yes | no |
| GET | `/api/admin/stats` | Stats — Admin console API (users, managers, stats, reviews moderation, lab certs, broadcast, delivery zones, booking approve/reject) | yes | no |
| POST | `/api/admin/strains/:id/lab-cert` | Lab cert — Admin console API (users, managers, stats, reviews moderation, lab certs, broadcast, delivery zones, booking approve/reject) | yes | no |
| GET | `/api/admin/users` | All users — Admin console API (users, managers, stats, reviews moderation, lab certs, broadcast, delivery zones, booking approve/reject) | yes | no |
| POST | `/api/debug/validate-initdata` | Validate init data — Admin console API (users, managers, stats, reviews moderation, lab certs, broadcast, delivery zones, booking approve/reject) | yes | no |

### `admin_ops` — 5 endpoints (5 live)

Admin ops API (system health, audit, media/S3 status & retry)

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| GET | `/api/admin/audit` | Audit — Admin ops API (system health, audit, media/S3 status & retry) | yes | no |
| POST | `/api/admin/media/retry-s3` | S3 — Admin ops API (system health, audit, media/S3 status & retry) | yes | no |
| GET | `/api/admin/media/status` | Status — Admin ops API (system health, audit, media/S3 status & retry) | yes | no |
| GET | `/api/admin/media/uploads` | Uploads — Admin ops API (system health, audit, media/S3 status & retry) | yes | no |
| GET | `/api/admin/system-health` | Health — Admin ops API (system health, audit, media/S3 status & retry) | yes | no |

### `cart` — 3 endpoints (3 live)

Cart API (read, merge anonymous cart, patch item)

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| GET | `/api/cart` | Cart — Cart API (read, merge anonymous cart, patch item) | yes | no |
| PATCH | `/api/cart/items/:item_id` | Cart item — Cart API (read, merge anonymous cart, patch item) | yes | no |
| POST | `/api/cart/merge` | Cart — Cart API (read, merge anonymous cart, patch item) | yes | no |

### `catalog` — 27 endpoints (27 live)

Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles)

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| GET | `/api/accessories` | Accessories — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| POST | `/api/accessories` | Accessory — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| DELETE | `/api/accessories/:id` | Accessory — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| GET | `/api/accessories/:id` | Accessory — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| PUT | `/api/accessories/:id` | Accessory — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| PUT | `/api/accessories/:id/availability` | Accessory availability — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| GET | `/api/accessory-sets` | Accessory sets — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| POST | `/api/accessory-sets` | Accessory set — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| DELETE | `/api/accessory-sets/:id` | Accessory set — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| PUT | `/api/accessory-sets/:id` | Accessory set — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| PUT | `/api/accessory-sets/:id/availability` | Accessory set availability — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| GET | `/api/sets` | Sets — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| POST | `/api/sets` | Set — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| DELETE | `/api/sets/:id` | Set — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| PUT | `/api/sets/:id` | Set — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| PUT | `/api/sets/:id/availability` | Set availability — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| GET | `/api/tea-products` | Tea products — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| POST | `/api/tea-products` | Tea product — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| DELETE | `/api/tea-products/:id` | Tea product — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| GET | `/api/tea-products/:id` | Tea product — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| PUT | `/api/tea-products/:id` | Tea product — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| PUT | `/api/tea-products/:id/availability` | Tea availability — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| GET | `/api/tea-sets` | Tea sets — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| POST | `/api/tea-sets` | Tea set — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| DELETE | `/api/tea-sets/:id` | Tea set — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| PUT | `/api/tea-sets/:id` | Tea set — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |
| PUT | `/api/tea-sets/:id/availability` | Tea set availability — Catalog CRUD (accessories, accessory sets, tea products, tea sets, sets + availability toggles) | yes | no |

### `chat` — 1 endpoints (0 live)

Telegram chat posting endpoint — module NOT declared in src/api/mod.rs → never compiled (dead)

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| POST | `/api/chat` | Chat post — Telegram chat posting endpoint — module NOT declared in src/api/mod.rs → never compiled (dead) | **NO** | no |

### `client_errors` — 4 endpoints (4 live)

Client error/event telemetry + admin report endpoints

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| GET | `/api/admin/client-errors` | Client errors — Client error/event telemetry + admin report endpoints | yes | no |
| GET | `/api/admin/promo-report` | Report — Client error/event telemetry + admin report endpoints | yes | no |
| POST | `/api/client-errors` | Client error — Client error/event telemetry + admin report endpoints | yes | no |
| POST | `/api/client-events` | Client event — Client error/event telemetry + admin report endpoints | yes | no |

### `debug` — 1 endpoints (1 live)

Init-data debug validator

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| GET | `/api/debug/validate-init-data` | Init data handler — Init-data debug validator | yes | no |

### `game` — 2 endpoints (2 live)

Shop game high-score persistence

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| GET | `/api/game/high-scores` | High scores — Shop game high-score persistence | yes | no |
| POST | `/api/game/high-scores` | High score — Shop game high-score persistence | yes | no |

### `garden` — 18 endpoints (18 live)

Garden game API (eligibility, plants, water/harvest, streak, rewards, config, achievements, leaderboard)

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| GET | `/api/garden/achievements` | User achievements — Garden game API (eligibility, plants, water/harvest, streak, rewards, config, achievements, leaderboard) | yes | no |
| POST | `/api/garden/achievements/notified` | Achievements notified — Garden game API (eligibility, plants, water/harvest, streak, rewards, config, achievements, leaderboard) | yes | no |
| GET | `/api/garden/config` | Config — Garden game API (eligibility, plants, water/harvest, streak, rewards, config, achievements, leaderboard) | yes | no |
| PUT | `/api/garden/config` | Config — Garden game API (eligibility, plants, water/harvest, streak, rewards, config, achievements, leaderboard) | yes | no |
| GET | `/api/garden/eligibility` | Garden eligibility — Garden game API (eligibility, plants, water/harvest, streak, rewards, config, achievements, leaderboard) | yes | no |
| PUT | `/api/garden/eligible` | Garden eligible — Garden game API (eligibility, plants, water/harvest, streak, rewards, config, achievements, leaderboard) | yes | no |
| POST | `/api/garden/force-seed` | Seed — Garden game API (eligibility, plants, water/harvest, streak, rewards, config, achievements, leaderboard) | yes | no |
| GET | `/api/garden/leaderboard` | Garden leaderboard — Garden game API (eligibility, plants, water/harvest, streak, rewards, config, achievements, leaderboard) | yes | no |
| GET | `/api/garden/plants` | User plants — Garden game API (eligibility, plants, water/harvest, streak, rewards, config, achievements, leaderboard) | yes | no |
| POST | `/api/garden/plants/:id/harvest` | Plant — Garden game API (eligibility, plants, water/harvest, streak, rewards, config, achievements, leaderboard) | yes | no |
| POST | `/api/garden/plants/:id/reset` | Plant — Garden game API (eligibility, plants, water/harvest, streak, rewards, config, achievements, leaderboard) | yes | no |
| POST | `/api/garden/plants/:id/water` | Plant — Garden game API (eligibility, plants, water/harvest, streak, rewards, config, achievements, leaderboard) | yes | no |
| POST | `/api/garden/plants/choose` | Plant — Garden game API (eligibility, plants, water/harvest, streak, rewards, config, achievements, leaderboard) | yes | no |
| GET | `/api/garden/products` | Garden products — Garden game API (eligibility, plants, water/harvest, streak, rewards, config, achievements, leaderboard) | yes | no |
| GET | `/api/garden/rewards` | User rewards — Garden game API (eligibility, plants, water/harvest, streak, rewards, config, achievements, leaderboard) | yes | no |
| POST | `/api/garden/rewards/:id/use` | Reward — Garden game API (eligibility, plants, water/harvest, streak, rewards, config, achievements, leaderboard) | yes | no |
| POST | `/api/garden/share-events` | Share event — Garden game API (eligibility, plants, water/harvest, streak, rewards, config, achievements, leaderboard) | yes | no |
| GET | `/api/garden/streak` | Garden streak — Garden game API (eligibility, plants, water/harvest, streak, rewards, config, achievements, leaderboard) | yes | no |

### `happy_hour` — 1 endpoints (1 live)

Happy hour pricing lookup

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| GET | `/api/happy-hour` | Happy hour — Happy hour pricing lookup | yes | no |

### `loyalty` — 8 endpoints (8 live)

Loyalty API (tiers, profile, bonus add/use, history, leaderboard, config)

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| GET | `/api/loyalty/:telegram_id` | Profile — Loyalty API (tiers, profile, bonus add/use, history, leaderboard, config) | yes | no |
| POST | `/api/loyalty/:telegram_id/bonus` | Bonus — Loyalty API (tiers, profile, bonus add/use, history, leaderboard, config) | yes | no |
| GET | `/api/loyalty/:telegram_id/bonus-history` | Bonus history — Loyalty API (tiers, profile, bonus add/use, history, leaderboard, config) | yes | no |
| POST | `/api/loyalty/:telegram_id/use-bonus` | Bonus — Loyalty API (tiers, profile, bonus add/use, history, leaderboard, config) | yes | no |
| GET | `/api/loyalty/config` | Loyalty config — Loyalty API (tiers, profile, bonus add/use, history, leaderboard, config) | yes | no |
| POST | `/api/loyalty/config` | Loyalty config — Loyalty API (tiers, profile, bonus add/use, history, leaderboard, config) | yes | no |
| GET | `/api/loyalty/leaderboard` | Leaderboard — Loyalty API (tiers, profile, bonus add/use, history, leaderboard, config) | yes | no |
| GET | `/api/loyalty/tiers` | Loyalty tiers — Loyalty API (tiers, profile, bonus add/use, history, leaderboard, config) | yes | no |

### `main` — 24 endpoints (24 live)

Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature)

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| GET | `/quests` | Spa handler — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | yes |
| GET | `/` | Spa handler — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | no |
| GET | `/accessories` | Spa handler — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | no |
| GET | `/admin` | Spa handler — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | no |
| GET | `/api-docs/openapi.json` | Move — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | no |
| GET | `/ar-hunt` | Spa handler — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | no |
| GET | `/cart` | Spa handler — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | no |
| GET | `/checkout` | Spa handler — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | no |
| GET | `/game` | Spa handler — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | no |
| GET | `/garden` | Spa handler — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | no |
| GET | `/location-quest` | Spa handler — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | no |
| GET | `/menu` | Spa handler — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | no |
| GET | `/metrics` | Move — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | no |
| GET | `/orders` | Spa handler — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | no |
| GET | `/profile` | Spa handler — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | no |
| GET | `/quest` | Spa handler — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | no |
| GET | `/referrals` | Spa handler — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | no |
| GET | `/sets` | Spa handler — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | no |
| GET | `/sommelier` | Spa handler — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | no |
| GET | `/success` | Spa handler — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | no |
| GET | `/tea` | Spa handler — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | no |
| GET | `/tech-tree` | Spa handler — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | no |
| GET | `/treasure-hunt` | Spa handler — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | no |
| GET | `/version.txt` | Version handler — Server-side routes: SPA fallback (index.html per deep link), /version.txt, /metrics (admin-gated), /api-docs/openapi.json (utoipa feature) | yes | no |

### `mod` — 2 endpoints (2 live)

Liveness (/api/ping) and DB-aware readiness (/health) probes

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| GET | `/api/ping` | Ping handler — Liveness (/api/ping) and DB-aware readiness (/health) probes | yes | no |
| GET | `/health` | Health handler — Liveness (/api/ping) and DB-aware readiness (/health) probes | yes | no |

### `orders` — 10 endpoints (10 live)

Orders API (create/list/detail/status/cancel, PromptPay QR, delivery zones)

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| GET | `/api/delivery/zones` | Delivery zones — Orders API (create/list/detail/status/cancel, PromptPay QR, delivery zones) | yes | no |
| GET | `/api/orders` | Orders — Orders API (create/list/detail/status/cancel, PromptPay QR, delivery zones) | yes | no |
| POST | `/api/orders` | Order — Orders API (create/list/detail/status/cancel, PromptPay QR, delivery zones) | yes | no |
| GET | `/api/orders/:id` | Order — Orders API (create/list/detail/status/cancel, PromptPay QR, delivery zones) | yes | no |
| POST | `/api/orders/:id/cancel` | Order — Orders API (create/list/detail/status/cancel, PromptPay QR, delivery zones) | yes | no |
| GET | `/api/orders/:id/details` | Order details — Orders API (create/list/detail/status/cancel, PromptPay QR, delivery zones) | yes | no |
| GET | `/api/orders/:id/promptpay-qr` | Promptpay qr — Orders API (create/list/detail/status/cancel, PromptPay QR, delivery zones) | yes | no |
| GET | `/api/orders/:id/status` | Order status — Orders API (create/list/detail/status/cancel, PromptPay QR, delivery zones) | yes | no |
| PUT | `/api/orders/:id/status` | Order status — Orders API (create/list/detail/status/cancel, PromptPay QR, delivery zones) | yes | no |
| GET | `/api/orders/user/:telegram_id` | User orders — Orders API (create/list/detail/status/cancel, PromptPay QR, delivery zones) | yes | no |

### `referrals` — 7 endpoints (7 live)

Referral API (my stats, share source, invitees, milestones, garden/quest invites, leaderboard)

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| GET | `/api/referrals/leaderboard` | Leaderboard — Referral API (my stats, share source, invitees, milestones, garden/quest invites, leaderboard) | yes | no |
| GET | `/api/referrals/me/:telegram_id` | My referrals — Referral API (my stats, share source, invitees, milestones, garden/quest invites, leaderboard) | yes | no |
| POST | `/api/referrals/me/:telegram_id/garden-invite` | Garden invite — Referral API (my stats, share source, invitees, milestones, garden/quest invites, leaderboard) | yes | no |
| GET | `/api/referrals/me/:telegram_id/invitees` | My invitees — Referral API (my stats, share source, invitees, milestones, garden/quest invites, leaderboard) | yes | no |
| GET | `/api/referrals/me/:telegram_id/milestones` | My milestones — Referral API (my stats, share source, invitees, milestones, garden/quest invites, leaderboard) | yes | no |
| POST | `/api/referrals/me/:telegram_id/quest-invite` | Quest invite — Referral API (my stats, share source, invitees, milestones, garden/quest invites, leaderboard) | yes | no |
| GET | `/api/referrals/me/:telegram_id/share-source` | Share source — Referral API (my stats, share source, invitees, milestones, garden/quest invites, leaderboard) | yes | no |

### `reviews` — 2 endpoints (2 live)

Strain/event reviews (list, create)

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| GET | `/api/reviews` | Reviews — Strain/event reviews (list, create) | yes | no |
| POST | `/api/reviews` | Review — Strain/event reviews (list, create) | yes | no |

### `share` — 1 endpoints (1 live)

Share-text preparation for invite links

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| POST | `/api/share/prepare` | Share — Share-text preparation for invite links | yes | no |

### `stars` — 4 endpoints (4 live)

Telegram Stars balance/history/add/spend

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| POST | `/api/stars/add` | Stars — Telegram Stars balance/history/add/spend | yes | no |
| GET | `/api/stars/balance/:telegram_id` | Balance — Telegram Stars balance/history/add/spend | yes | no |
| GET | `/api/stars/history/:telegram_id` | History — Telegram Stars balance/history/add/spend | yes | no |
| POST | `/api/stars/spend` | Stars — Telegram Stars balance/history/add/spend | yes | no |

### `strains` — 7 endpoints (7 live)

Strain catalog API (list, detail, availability, strain-of-day, lab certs, bulk marketing)

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| GET | `/api/strains` | Strains — Strain catalog API (list, detail, availability, strain-of-day, lab certs, bulk marketing) | yes | no |
| GET | `/api/strains/:id` | Strain — Strain catalog API (list, detail, availability, strain-of-day, lab certs, bulk marketing) | yes | no |
| PUT | `/api/strains/:id/availability` | Availability — Strain catalog API (list, detail, availability, strain-of-day, lab certs, bulk marketing) | yes | no |
| GET | `/api/strains/:id/lab-certs` | Lab certs — Strain catalog API (list, detail, availability, strain-of-day, lab certs, bulk marketing) | yes | no |
| PUT | `/api/strains/:id/strain-of-day` | Strain of day — Strain catalog API (list, detail, availability, strain-of-day, lab certs, bulk marketing) | yes | no |
| POST | `/api/strains/bulk-marketing` | Set marketing — Strain catalog API (list, detail, availability, strain-of-day, lab certs, bulk marketing) | yes | no |
| GET | `/api/strains/strain-of-day` | Strains of day — Strain catalog API (list, detail, availability, strain-of-day, lab certs, bulk marketing) | yes | no |

### `tech_tree` — 4 endpoints (4 live)

Tech tree API (nodes, detail, complete, achievements)

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| GET | `/api/tech-tree/achievements` | Achievements — Tech tree API (nodes, detail, complete, achievements) | yes | no |
| GET | `/api/tech-tree/nodes` | Tech nodes — Tech tree API (nodes, detail, complete, achievements) | yes | no |
| GET | `/api/tech-tree/nodes/:id` | Tech node — Tech tree API (nodes, detail, complete, achievements) | yes | no |
| POST | `/api/tech-tree/nodes/:id/complete` | Tech node — Tech tree API (nodes, detail, complete, achievements) | yes | no |

### `unified_router` — 16 endpoints (0 live)

TURBOTBOT multi-brand unified API (brands, providers, services, orders, analytics, settings, logs) — src/unified is not declared in main.rs/lib.rs → never compiled (dead)

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| GET | `/api/v1/whitelabel/` | Unified router — TURBOTBOT multi-brand unified API (brands, providers, services, orders, analytics, settings, logs) — src/unified is not declared in main.rs/lib.rs → never compiled (dead) | **NO** | no |
| GET | `/api/v1/whitelabel/analytics` | Analytics — TURBOTBOT multi-brand unified API (brands, providers, services, orders, analytics, settings, logs) — src/unified is not declared in main.rs/lib.rs → never compiled (dead) | **NO** | no |
| GET | `/api/v1/whitelabel/brands` | Brands — TURBOTBOT multi-brand unified API (brands, providers, services, orders, analytics, settings, logs) — src/unified is not declared in main.rs/lib.rs → never compiled (dead) | **NO** | no |
| GET | `/api/v1/whitelabel/brands/:slug` | Brand by slug — TURBOTBOT multi-brand unified API (brands, providers, services, orders, analytics, settings, logs) — src/unified is not declared in main.rs/lib.rs → never compiled (dead) | **NO** | no |
| GET | `/api/v1/whitelabel/logs` | Logs — TURBOTBOT multi-brand unified API (brands, providers, services, orders, analytics, settings, logs) — src/unified is not declared in main.rs/lib.rs → never compiled (dead) | **NO** | no |
| POST | `/api/v1/whitelabel/orders` | Order — TURBOTBOT multi-brand unified API (brands, providers, services, orders, analytics, settings, logs) — src/unified is not declared in main.rs/lib.rs → never compiled (dead) | **NO** | no |
| POST | `/api/v1/whitelabel/orders/:id/cancel` | Order — TURBOTBOT multi-brand unified API (brands, providers, services, orders, analytics, settings, logs) — src/unified is not declared in main.rs/lib.rs → never compiled (dead) | **NO** | no |
| PUT | `/api/v1/whitelabel/orders/:id/status` | Order status — TURBOTBOT multi-brand unified API (brands, providers, services, orders, analytics, settings, logs) — src/unified is not declared in main.rs/lib.rs → never compiled (dead) | **NO** | no |
| GET | `/api/v1/whitelabel/orders/user` | User orders — TURBOTBOT multi-brand unified API (brands, providers, services, orders, analytics, settings, logs) — src/unified is not declared in main.rs/lib.rs → never compiled (dead) | **NO** | no |
| GET | `/api/v1/whitelabel/providers` | Providers — TURBOTBOT multi-brand unified API (brands, providers, services, orders, analytics, settings, logs) — src/unified is not declared in main.rs/lib.rs → never compiled (dead) | **NO** | no |
| GET | `/api/v1/whitelabel/providers/:id` | Provider by id — TURBOTBOT multi-brand unified API (brands, providers, services, orders, analytics, settings, logs) — src/unified is not declared in main.rs/lib.rs → never compiled (dead) | **NO** | no |
| PUT | `/api/v1/whitelabel/providers/:id/rating` | Provider rating — TURBOTBOT multi-brand unified API (brands, providers, services, orders, analytics, settings, logs) — src/unified is not declared in main.rs/lib.rs → never compiled (dead) | **NO** | no |
| GET | `/api/v1/whitelabel/services` | Services — TURBOTBOT multi-brand unified API (brands, providers, services, orders, analytics, settings, logs) — src/unified is not declared in main.rs/lib.rs → never compiled (dead) | **NO** | no |
| GET | `/api/v1/whitelabel/services/:id` | Service by id — TURBOTBOT multi-brand unified API (brands, providers, services, orders, analytics, settings, logs) — src/unified is not declared in main.rs/lib.rs → never compiled (dead) | **NO** | no |
| GET | `/api/v1/whitelabel/settings` | System settings — TURBOTBOT multi-brand unified API (brands, providers, services, orders, analytics, settings, logs) — src/unified is not declared in main.rs/lib.rs → never compiled (dead) | **NO** | no |
| PUT | `/api/v1/whitelabel/settings` | System settings — TURBOTBOT multi-brand unified API (brands, providers, services, orders, analytics, settings, logs) — src/unified is not declared in main.rs/lib.rs → never compiled (dead) | **NO** | no |

### `upload` — 1 endpoints (1 live)

Image/video upload endpoint (own 110 MB body limit)

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| POST | `/api/upload` | Upload file — Image/video upload endpoint (own 110 MB body limit) | yes | no |

### `users` — 1 endpoints (1 live)

User profile lookup by Telegram ID

| Method | Path | Purpose | Live | tours |
|---|---|---|---|---|
| GET | `/api/users/me/:telegram_id` | My profile — User profile lookup by Telegram ID | yes | no |

## 7. Brand / whitelabel configs

| Brand / skin | Config file(s) | Notes |
|---|---|---|
| Good Time Agency (GTA) — primary app identity | `manifest.json + src/ui/theme/mod.rs (BrandBar)` | PWA manifest name 'Good Time Agency', short_name 'GTA'; header lockup 'Good Time / Agency'. This is the app the router renders. |
| GIVEL Phuket / givel | `config/partners.json (+ dist.bak-givel/ legacy build)` | Single shared partner/services config (partner id 'avocadovpn', services quests/events/concierge/givel_bot/support) rendered by the Services tab (include_str!) and served by GET /api/partners. Givel styling copied 1:1 into services_screen.rs; Givel naming in profile_screen.rs; orphan givel/object_detail_screen.rs. |
| TURBOTBOT (turbobot concierge) | `turbobot_config.json, turbobot_config.local.json, turbobot_config_en.json, turbobot_config_en.local.json, turbobot_concierge.t27, turbobot_concierge_en.t27, turbobot_orchestration.t27, turbobot_orchestration_en.t27, turbobot_host.mjs, turbobot_host_en.mjs, src/ui/turbobot_catalog.rs` | Concierge skin: RU + EN configs (role 'standby', tma_url https://turbobot.services/tma/, 5 service categories home/business/personal/tech/vip, tiers Basic/Standard/Premium/VIP, cities Moscow/SPb/Kazan/Sochi/Ekb, 08:00-22:00 MSK). Its screens (transport, application) are compiled but shadowed in the router; turbobot_catalog.rs compiles with 0 references. |
| Woody Weedbot / woody (Woody Weedpecker) | `woody_concierge_bot.t27 (+ admin token HMAC key 'WoodyWeedBotAdmin' in src/api/auth.rs)` | Legacy cannabis/shop skin: strains, lab certs, strains-of-day, shop game and garden are Woody-era features; concierge spec file for the Woody bot. |
| Whitelabel engine (generic brand factory) | `whitelabel.config.json, whitelabel_engine.t27, whitelabel_manager.t27/.js/.mjs, whitelabel_cli.mjs, whitelabel_quick_start.mjs/.t27, README_whitelabel.md` | Brand CRUD API contract (/brands, /brands/{id}, /preview), template categories, default colors, feature flags. Targets the TURBOTBOT concierge, not the GTA router. |
| Whitelabel templates (10 skins) | `whitelabel_templates/{business,education,health,luxury,tech} + *_concierge, whitelabel_templates/README.md` | Pre-configured brand skins: business, business_concierge, education, education_concierge, health, health_concierge, luxury, luxury_concierge, tech, tech_concierge (theme, colors, fonts, services, pricing tiers). |
| Unified multi-brand core (unimplemented at runtime) | `unified_core.t27, src/unified/*, unified_dashboard.html` | t27 spec + Rust prototype for Brand/slug/BrandTheme, providers, analytics ('platform_name TURBOTBOT', state.turbobot.active_brands). src/unified is not declared in main.rs/lib.rs → dead code. |
| whitelabel_brands/ (brand registry directory) | `whitelabel_brands/ (EMPTY)` | Directory exists but contains NO brand files — no per-brand JSON skins on disk in this branch; brand data lives only in the (dead) unified prototype / whitelabel manager defaults. |
| Leela | `(none)` | No 'leela' string anywhere in the repo (searched src/, configs, docs, t27 specs) — leela is not a skin of this app in this branch. |

Key facts:

- `whitelabel_brands/` is **empty** on `wip/2026-12-18` (0 files) — there are no per-brand JSON skins on disk; brand theming today is hard-coded (black/white GTA palette in `styles/main.css` + `src/ui/theme/mod.rs`).
- `config/partners.json` is the single shared brand payload (GTA + GIVEL PHUKET + AvocadoVPN partner + 5 services: quests, events, concierge, givel_bot, support). It is `include_str!`-compiled into the Services screen **and** served by `GET /api/partners`, so the tab and the API cannot drift.
- `turbobot_config*.json` (RU/EN, prod+local) and the `*.t27` concierge specs describe the TURBOTBOT concierge skin; `unified_core.t27` + `src/unified/` are the multi-brand core prototype.
- No 'leela' reference exists anywhere in this repo — leela is not a skin of this app in this branch.

## 8. Dead-code ledger (compiled or orphaned, not reachable)

| Item | Type | Why dead |
|---|---|---|
| `/catalog`, `/transport`, `/application`, `/menu`, `/sets`, `/sommelier`, `/accessories`, `/tea`, `/cart`, `/checkout` | routes (10) | Route variants exist; handlers render `AgencyHomeScreen` — legacy product tabs closed for users |
| `catalog_screen.rs`, `transport_screen.rs`, `application_screen.rs`, `menu_screen.rs`, `sets_screen.rs`, `sommelier_screen.rs`, `accessories_screen.rs`, `tea_screen.rs`, `cart_screen.rs`, `checkout_screen.rs`, `home_screen.rs` | screens (11) | Compiled via `screens/mod.rs`, zero references from `routes.rs` (shadowed) |
| `src/ui/givel/object_detail_screen.rs` | screen (1) | No `pub mod givel;` in `src/ui/mod.rs` → never compiled |
| `src/ui/turbobot_catalog.rs` | module | Declared in `src/ui/mod.rs`, 0 references (TURBOTBOT catalog domain) |
| `src/api/chat.rs` (`POST /api/chat`) | api | No `pub mod chat;` in `src/api/mod.rs` → never compiled; its own wiring test would flag it, so it is an orphan |
| `src/api/observability.rs` | module | Not declared in `src/api/mod.rs` → never compiled (no routes fn) |
| `src/unified/*` (16 endpoints) | api | `src/unified` not declared in `src/main.rs`/`src/lib.rs` → never compiled; multi-brand prototype |
| `src/main.rs` SPA fallbacks `/quest`, `/treasure-hunt`, `/ar-hunt`, `/location-quest` | server routes | Serve `index.html` for paths that no longer exist in the Dioxus router (legacy hunt features) |

## 9. Method / caveats

- Endpoint inventory = every `.route()` registration under `src/api/`, `src/main.rs`, `src/unified/` (198 registrations); the SPA fallback GETs are server-side HTML routes and are included in the endpoint tables with their file.
- Live/dead classification is derived from module declarations (`pub mod`) and `.merge()` calls, not from runtime probing; nothing was executed against a running server.
- RU labels are taken verbatim from `src/locales.rs` and screen literals; HE (עברית) strings also exist in `locales.rs` (3-language UI: RU/EN/HE).
- 33 screen files counted as: 32 under `src/ui/screens/` + `src/ui/givel/object_detail_screen.rs`. `src/ui/screens/mod.rs` declares 32 modules.
