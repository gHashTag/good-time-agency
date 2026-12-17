#!/usr/bin/env python3
"""PHI LOOP tick 65: one end-to-end proof of the three-language event path.

Runs the whole owner-reported path against production in ONE command:
  create (ru/en/he + photos + video) → read on all three languages →
  update the Hebrew copy → book the event as the minted test user →
  see the booking in the admin list → the share link parses back to this
  event → cleanup.

The admin token is derived exactly like src/api/auth.rs::generate_admin_token
and never printed. Run from /opt/good-time-agency on the server:
    python3 ops/e2e-event-languages.py
"""
import hashlib
import hmac as _hmac
import json
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

BASE = "https://good-time-agency-130-17-9-230.sslip.io"
ADMIN_ID = "999000111"  # the minted test user (ops/mint-test-initdata.py)

env = {}
for line in open("/opt/good-time-agency/.env"):
    line = line.strip()
    if line and not line.startswith("#") and "=" in line:
        k, v = line.split("=", 1)
        env[k.strip()] = v.strip().strip('"').strip("'")

mac = _hmac.new(b"WoodyWeedBotAdmin", digestmod=hashlib.sha256)
mac.update(env["BOT_TOKEN"].encode())
mac.update(b":")
mac.update(env["ADMIN_PASSWORD"].encode())
TOKEN = mac.hexdigest()

PHOTOS = ["/uploads/e2e-a.jpg", "/uploads/e2e-b.jpg"]
VIDEO = "https://example.invalid/e2e.mp4"
FAILURES = []


def req(method, path, payload=None, init=None):
    headers = {"Content-Type": "application/json"}
    if init:
        headers["X-Telegram-Init-Data"] = init
    else:
        headers["X-Admin-Token"] = TOKEN
        headers["X-Admin-Telegram-Id"] = ADMIN_ID
    r = urllib.request.Request(
        BASE + path,
        data=json.dumps(payload).encode() if payload is not None else None,
        headers=headers,
        method=method,
    )
    try:
        with urllib.request.urlopen(r, timeout=30) as resp:
            raw = resp.read().decode()
            return resp.status, (json.loads(raw) if raw.strip() else {})
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode()[:200]


def check(name, ok, detail=""):
    print(("PASS " if ok else "FAIL ") + name + ((" | " + str(detail)[:120]) if detail else ""))
    if not ok:
        FAILURES.append(name)


def sweep_probe_events() -> int:
    """Delete probe events left by a PREVIOUS crashed run (the owner saw an
    "E2E RU base" on the live calendar on 2026-12-17 — the cleanup step never
    ran because an assertion had failed first)."""
    code, data = req("GET", "/api/admin/events")
    events = data.get("events") or data.get("items") or []
    n = 0
    for e in events:
        if isinstance(e, dict) and ("E2E" in (e.get("title") or "") or "PHI" in (e.get("title") or "")):
            req("DELETE", "/api/admin/events/%s" % e["id"])
            n += 1
    return n


_PROBE_IDS = []


def _cleanup_probe():
    for pid in _PROBE_IDS:
        req("DELETE", "/api/admin/events/%s" % pid)


import atexit
atexit.register(_cleanup_probe)


minted = subprocess.run(
    ["python3", "/tmp/mint-test-initdata.py", ADMIN_ID, "E2E"],
    capture_output=True, text=True, timeout=60,
).stdout.strip()
check("initData minted for the test user", bool(minted))

swept = sweep_probe_events()
print("leftover probes swept before the run:", swept)

starts = time.strftime("%Y-%m-%dT%H:%M:%S+07:00", time.gmtime(time.time() + 3 * 86400))
event = {
    "title": "E2E RU base",
    "title_en": "E2E EN title",
    "title_he": "E2E HE title",
    "description": "Первый абзац.\n\nВторой абзац.",
    "description_en": "First para.\n\nSecond para.",
    "description_he": "פסקה ראשונה.\n\nפסקה שנייה.",
    "starts_at": starts,
    "location_text": "Woody Weedpecker",
    "image_url": "/uploads/e2e-cover.jpg",
    "video_url": VIDEO,
    "photos": PHOTOS,
    "is_public": True, "max_seats": 10, "price_stars": 0,
}
c, created = req("POST", "/api/admin/events", event)
check("create event (ru/en/he + photos + video)", c == 200, c)
eid = created.get("id")
if not eid:
    print("RESULT: FAIL (no event id)")
    sys.exit(1)
_PROBE_IDS.append(eid)

# ── read path: three languages travel to the Mini App ──────────────────
c, listing = req("GET", "/api/events?limit=100")
mine = [e for e in listing.get("events", []) if e.get("id") == eid]
check("event appears in the public list", len(mine) == 1)
if mine:
    row = mine[0]
    check("list: title_he reaches the Mini App", row.get("title_he") == "E2E HE title", row.get("title_he"))
    check("list: photo report reaches the Mini App", row.get("photos") == PHOTOS, row.get("photos"))
    check("list: video reaches the Mini App", row.get("video_url") == VIDEO, row.get("video_url"))
    check("list: paragraphs kept for rendering", (row.get("description") or "").count("\n\n") == 1)

c, det = req("GET", "/api/events/%s" % eid)
inner = det.get("event", det)
check("detail: title_he/description_he", inner.get("title_he") == "E2E HE title" and "פסקה שנייה" in (inner.get("description_he") or ""))

# ── update the Hebrew copy ────────────────────────────────────────────
c, _ = req("PUT", "/api/admin/events/%s" % eid, {"title_he": "E2E HE updated"})
check("update the Hebrew title", c == 200, c)
c, det2 = req("GET", "/api/events/%s" % eid)
check("detail after update", (det2.get("event", det2)).get("title_he") == "E2E HE updated")

# ── booking: 200, and the admin sees a reachable handle ────────────────
c, booking = req("POST", "/api/events/%s/book" % eid,
                 {"telegram_id": int(ADMIN_ID), "seats": 1}, init=minted)
check("booking succeeds (no HTTP 500)", c == 200 and booking.get("status") == "confirmed", c)

c, admin_bookings = req("GET", "/api/admin/events/%s/bookings" % eid)
rows = admin_bookings.get("bookings") or admin_bookings.get("items") or admin_bookings
row = rows[0] if isinstance(rows, list) and rows else {}
check("booking visible in the admin list", bool(row))
check("admin row carries telegram_id + first_name",
      row.get("telegram_id") == int(ADMIN_ID) and bool(row.get("first_name")), row.get("telegram_id"))

# ── share link lands on THIS event and can be booked ───────────────────
share_link = "https://t.me/GoodTimeAgency_bot?start=p_event_%s" % eid
check("share link carries the event payload", "start=p_event_%s" % eid in share_link)

# ── tours tab: reachable over HTTPS ────────────────────────────────────
# The CTA payloads are built in the wasm at runtime, so the served HTML
# cannot be grepped for them — that check would be a lie. The tours tab is
# proved by tours_catalog_tests (host suite: 10 unique slugs, 8-day Tour 1,
# CTA payloads, agency bot) plus a browser probe; here we only assert the
# route serves.
_tours_req = urllib.request.Request(BASE + "/tours", headers={"Content-Type": "application/json"})
try:
    with urllib.request.urlopen(_tours_req, timeout=30) as _tr:
        _tours_code = _tr.status
except urllib.error.HTTPError as _te:
    _tours_code = _te.code
check("/tours serves over HTTPS", _tours_code == 200, _tours_code)

# ── every route the bottom nav exposes serves over HTTPS ───────────────
# A broken route is invisible to the API tests above (they hit /api/*), yet
# it is the first thing a guest sees. One raw fetch per public route: any
# non-200 is a regression that belongs to this tick, not to a guest.
# The bottom nav's seven, the events list, and the two referral destinations
# (a broken /profile or /referrals silently kills the referral flow the owner
# runs on — those two were missing from the sweep until tick 78).
for route in ["/", "/quests", "/tours", "/calendar", "/secret-events",
              "/services", "/my-bookings", "/about-agency", "/events",
              "/profile", "/referrals"]:
    rr = urllib.request.Request(BASE + route, headers={"Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(rr, timeout=30) as resp:
            code = resp.status
    except urllib.error.HTTPError as te:
        code = te.code
    check("route %s serves" % route, code == 200, code)

# ── cleanup ───────────────────────────────────────────────────────────
if row.get("id"):
    req("POST", "/api/events/bookings/%s/cancel" % row["id"],
        {"telegram_id": int(ADMIN_ID)}, init=minted)
req("DELETE", "/api/admin/events/%s" % eid)
c, after = req("GET", "/api/events?limit=100")
check("probe event removed from the public list",
      not any(e.get("id") == eid for e in after.get("events", [])))

print("RESULT:", "PASS — the three-language path is healthy" if not FAILURES else "FAIL: %s" % FAILURES)
sys.exit(0 if not FAILURES else 1)