#!/usr/bin/env python3
"""Generate a Telegram WebApp initData string signed with a given bot token.

Reads the bot token from an env file (one of BOT_TOKEN=... or just the raw
token).  Prints ONLY the initData string (no token values), plus username/id
and sha256(first8) of the token for identification.
"""
import sys
import os
import hmac
import hashlib
import base64
import json
import urllib.parse
import time

ENV_FILE = None
if len(sys.argv) >= 2:
    ENV_FILE = sys.argv[1]
else:
    ENV_FILE = "/Users/playom/.t27-vault/dsh-t27-bot.env"

def read_token(env_file):
    token = None
    with open(env_file) as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            if line.startswith("BOT_TOKEN="):
                token = line.split("=", 1)[1].strip()
                break
            # try "KEY = value" form
            if "=" in line:
                k, v = line.split("=", 1)
                if k.strip().upper() == "BOT_TOKEN":
                    token = v.strip()
                    break
    if not token:
        # last line might be raw token
        with open(env_file) as f:
            raw = f.read().strip()
        if ":" in raw and len(raw) > 40:
            token = raw
    return token

def botpart(token):
    # bot part is before ":" e.g. 9234650226:ABC...
    return token.split(":")[0] if ":" in token else "?"

def token_hash8(token):
    return hashlib.sha256(token.encode()).hexdigest()[:8]

def make_init_data(token):
    now = int(time.time())
    user = {"id": 123456789, "first_name": "Test", "username": "testuser", "language_code": "en", "is_bot": False}
    pairs = {
        "auth_date": str(now),
        "chat_instance": "test_chat_instance_001",
        "chat_type": "sender",
        "start_param": "test",
        "user": urllib.parse.quote(json.dumps(user, separators=(",", ":"))),
    }
    # data_check_string: sorted keys, URL-decoded values joined with \n
    items = sorted(pairs.items())
    dcs = "\n".join(f"{k}={v}" for k, v in items)
    secret_key = hmac.new(b"WebAppData", token.encode(), hashlib.sha256).digest()
    sig = hmac.new(secret_key, dcs.encode(), hashlib.sha256).hexdigest()
    pairs["hash"] = sig
    # build initData string preserving URL-encoding of user
    parts = [f"{k}={v}" for k, v in pairs.items()]
    init_data = "&".join(parts)
    return init_data, dcs, sig

token = read_token(ENV_FILE)
bp = botpart(token)
h8 = token_hash8(token)

init_data, dcs, sig = make_init_data(token)

# Output: only username/id/h8 (from botpart), NO token value
# We cannot get username from token locally without a network call; report id + h8.
print("BOT_PART_ID=" + bp)
print("TOKEN_SHA256_FIRST8=" + h8)
print("INITDATA=" + init_data)
print("DATA_CHECK_STRING=" + dcs)
print("SIGNATURE=" + sig)
