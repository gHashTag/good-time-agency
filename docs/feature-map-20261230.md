# Good Time Agency — old app → new spec map (tours first)

- Old app: `gHashTag/good-time-agency` @ `wip/2026-12-18` — full inventory: [`inventory-20261229.md`](inventory-20261229.md)
  (32 routes, 33 screens, 22 tabs, 198 endpoints, 9 brand configs).
- New version repo: `gHashTag/good-time-agency-v2` (fork of main) — see §4.
- New build: `t27-apps-factory` → `dist/goodtime.html`, published at
  `https://t27.ai/apps/goodtime/` · sha256 `8777aa2d3fea76910acbab673f8d54e2b30f23af729260c9297e7ed8bb81165c`.
- Registry of real clients + their hashes: `specs/clients.t27` in `gHashTag/ghashtag.github.io`.
- Status vocabulary: **live** = served on t27.ai and hash-verified · **spec** = declared in a `.t27`
  with tests, not in the app build yet · **missing** = in the old app, in neither build nor spec.

## 1. Tours / экскурсии / туры (FIRST)

| Old feature (old app) | New spec | Status |
|---|---|---|
| `/events` — Events / tours list (EN+RU), month chips, booking CTA | goodtime app build, `Events` tab | **live** |
| `/events/:id` — tour detail, photos, share, book + waitlist | goodtime app build, event card in `Events` | **live (list+card); detail page partial** |
| `POST /api/events/:id/book` — booking | goodtime app `plan` form ("Send the plan", "The request is ready") | **live (form, off-line: no API)** |
| `POST /api/events/:id/waitlist` — waitlist | — | **missing** |
| `GET /api/events`, `GET /api/events/:id` — tours data feed | `examples/specs/goodtime.t27` words/catalog | **spec** (static data in build; no live API) |
| `/calendar` — Calendar of events | goodtime app `plan` tab + `calendar` section | **live** |
| `/quests` — island quest tours | — | **missing** |
| `/secret-events` — secret events | — | **missing** |
| `/my-bookings` — my bookings, cancel, organizer approval | — | **missing** |
| `/services` — own services + partners (Phangan) | goodtime app `Events`/guest flow; `funnels/goodtime.t27` (partner machine) | **spec (partners) / live (services as events)** |
| `/transport` — transport services (TURBOTBOT screen) | `turbobot_concierge.t27` (own app: `/apps/turbobot/`) | **live in turbobot, missing in goodtime** |
| `/application` — concierge service application | `funnels/goodtime.t27` — invite → terms → listing → live (7-row move table, fail-closed) | **spec** |
| `/about-agency` — about / contact | goodtime app `home` copy | **live (text)** |

## 2. Guest card / клиент

| Old feature | New spec | Status |
|---|---|---|
| Guest card (`/profile`, "guests" data, RU/EN) | goodtime app build: `guests`, `e-guests`, `q-guests` sections | **live** |
| Cart / checkout / orders (`/cart`, `/checkout`, `/success/:id`, `/orders`, `/orders/:id`) | — | **missing** |
| Catalog & menu (`/catalog`, `/menu`, `/sets`, `/sommelier`, `/accessories`, `/tea`) | — | **missing** |
| Loyalty & referrals (`/profile` quests, `/referrals`, keys/XP) | — | **missing** |

## 3. Admin for events / funnels / partner onboarding

| Old feature | New spec | Status |
|---|---|---|
| Admin console — 16 tabs (`/admin`, `admin_ops`, quests_admin, profile_quests_admin) | goodtime app: no admin tab; old app has full admin screens | **missing in new build** (old app: live) |
| Partner onboarding (invite → terms → first listing → live) | `t27-apps-factory` `funnels/goodtime.t27` + `tests/funnels.test.mjs`, branch `feat/funnel-specs` @ `c4ac61d` | **spec, tests green** |
| Same machine for the other brands | `funnels/givel.t27`, `funnels/leela.t27`, `funnels/teahouse.t27` | **spec, tests green** |
| Events admin (create/edit event, bookings) | old `admin_screen.rs` + `POST /api/admin/events` | **missing in new build** |

## 4. good-time-agency-v2 (fork of main)

`gHashTag/good-time-agency-v2`, clone `/Users/playra/.hermes/cache/scratch/gta-v2`,
HEAD `d413232`, branch `main`. Per-feature diff old → v2: appended by the v2 scan below.

Measured 2026-12-30 from the clone (routes enum + `src/ui/screens/`), tours first:

| Feature | v2 state |
|---|---|
| `/tours` — tours as a first-class route + `tours_screen.rs` | **new in v2** (the old app has no `/tours`; tours lived inside `/events`) |
| `/events`, `/events/:id` — events & tour detail | same |
| `/services`, `/transport`, `/application` | same |
| `/quests`, `/calendar`, `/secret-events`, `/my-bookings`, `/about-agency` | same |
| `/cart`, `/checkout`, `/success/:id`, `/orders`, `/orders/:id` | same |
| `/catalog`, `/sommelier`, `/profile`, `/referrals`, `/admin`, `/agency/quests(/:id)`, `/game`, `/skate`, `/tech-tree` | same |
| `/accessories`, `/garden`, `/menu`, `/sets`, `/tea` (5 commerce screens) | **dropped in v2** (`accessories_screen.rs`, `garden_screen.rs`, `menu_screen.rs`, `sets_screen.rs`, `tea_screen.rs` are gone) |
| counts | routes 31 → 27 (−5 commerce, +1 `/tours`); screens 33 → 29 (−5, +1 `tours_screen.rs`) |
| api modules (`src/api/`) | same set: admin, admin_ops, auth, cart, catalog, chat, events, game, garden, happy_hour, loyalty, orders, partners, quests, transport ... |

Read: v2 made **tours a tab of their own** and removed the shop screens. The client's
"all the logic" list = v2's tours core **plus** the 5 dropped commerce screens **plus**
the admin/loyalty/cart screens that exist in v2 but not in the deployed factory build.

## 5. What the deployed goodtime build is, exactly

Tabs: `home`, `events`, `plan`. Sections seen in the build: `guests`, `e-guests`,
`q-guests`, `calendar`, `events`. Languages: EN + Русский. No admin, no cart,
no quests, no referrals, no funnels UI, no live API — the app is a
self-contained file (`8777aa2d…`), and the partner machine exists only as a
tested spec (`funnels/goodtime.t27`). Everything in **missing** rows above is
old-app logic that the new build has to absorb before the client's
"all the logic" request is met.
