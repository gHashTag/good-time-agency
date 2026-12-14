#!/usr/bin/env python3
"""Mint a signed Telegram initData for a TEST user (uid >= 999000000) using
the good-time-agency service BOT_TOKEN from its process environment.
Prints ONLY the initData query string; the token is never printed.
Run ON THE SERVER:  python3 ops/mint-test-initdata.py 999000111 [FirstName]
"""
import hashlib
import hmac
import json
import subprocess
import sys
import time
import urllib.parse

uid = int(sys.argv[1]) if len(sys.argv) > 1 else 999000111
assert uid >= 999_000_000, "refusing non-test uid (must be >= 999000000)"
first = sys.argv[2] if len(sys.argv) > 2 else "E2E"

pid = subprocess.check_output(
    ["systemctl", "show", "good-time-agency", "-p", "MainPID", "--value"], text=True
).strip()
env = {}
for e in open(f"/proc/{pid}/environ", "rb").read().split(b"\0"):
    if b"=" in e:
        k, v = e.split(b"=", 1)
        env[k.decode()] = v.decode(errors="ignore")
tok = env.get("BOT_TOKEN", "")
assert tok, "BOT_TOKEN missing in service environment"

user = json.dumps(
    {"id": uid, "first_name": first, "username": "e2e_referral_test"},
    separators=(",", ":"),
)
pairs = {"auth_date": str(int(time.time())), "query_id": "AAE2Etest", "user": user}
dcs = "\n".join(k + "=" + pairs[k] for k in sorted(pairs))
secret = hmac.new(b"WebAppData", tok.encode(), hashlib.sha256).digest()
h = hmac.new(secret, dcs.encode(), hashlib.sha256).hexdigest()
print("&".join(k + "=" + urllib.parse.quote(pairs[k], safe="") for k in sorted(pairs)) + "&hash=" + h)
