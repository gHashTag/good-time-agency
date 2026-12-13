#!/usr/bin/env python3
"""Credential guard: no password-bearing DSN on a public host, no `sk-` token.

Scope: every tracked text file (`git ls-files`). Read-only. Prints
`file:line category` only; values are never printed.

Rules:
- A DSN (`postgres`/`postgresql`/`mysql`/`mongodb`/`redis`) with userinfo
  `user:password` on a public FQDN is a finding. Local hosts, dotless
  service names (docker), and reserved example/test domains are allowed.
- A token-shaped `sk-` value (12+ characters) is a finding.
"""
from __future__ import annotations

import re
import subprocess
import sys

DSN = re.compile(
    r"\b(?:postgres(?:ql)?|mysql|mongodb(?:\+srv)?|redis)://"
    r"(?P<userinfo>[^\s\"'<>/@]+)@(?P<host>[^\s\"'<>/:]+)"
)
SK = re.compile(r"(?<![A-Za-z0-9])sk-[A-Za-z0-9_-]{12,}")
ALLOWED_HOST_SUFFIXES = (".example.com", ".example", ".test", ".invalid", ".local")
LOCAL_HOSTS = {"localhost", "127.0.0.1", "::1", "[::1]"}
SKIP_FILES = {"Cargo.lock", "scripts/check_secret_dsn.py"}


def is_public_host(host: str) -> bool:
    h = host.lower().strip("[]")
    if h in LOCAL_HOSTS or "." not in h:
        return False
    return not h.endswith(ALLOWED_HOST_SUFFIXES)


def iter_tracked():
    out = subprocess.run(
        ["git", "ls-files", "-z"], capture_output=True, check=True
    ).stdout
    for raw in out.split(b"\0"):
        if not raw:
            continue
        path = raw.decode()
        if path in SKIP_FILES or path.startswith(("target/", "node_modules/")):
            continue
        yield path


def main() -> int:
    findings: set[tuple[str, int, str]] = set()
    for path in iter_tracked():
        try:
            data = open(path, "rb").read()
        except OSError:
            continue
        if b"\0" in data[:4096]:
            continue
        text = data.decode("utf-8", "replace")
        for lineno, line in enumerate(text.splitlines(), 1):
            for match in DSN.finditer(line):
                if ":" in match.group("userinfo") and is_public_host(
                    match.group("host")
                ):
                    findings.add((path, lineno, "password-dsn"))
            if SK.search(line):
                findings.add((path, lineno, "sk-token"))

    for path, lineno, kind in sorted(findings):
        print(f"{path}:{lineno} {kind}")
    if findings:
        print(f"FAIL: {len(findings)} finding(s)", file=sys.stderr)
        return 1
    print("OK: no password DSN on a public host; no token-shaped sk- value")
    return 0


if __name__ == "__main__":
    sys.exit(main())
