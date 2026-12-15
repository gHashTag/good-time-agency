#!/usr/bin/env python3
"""PHI LOOP assets audit (READ-ONLY): breakdown of dist/assets + DB cross-check.

Run ON THE SERVER:  python3 ops/assets-audit.py [/opt/good-time-agency/dist/assets]
Reads DATABASE_URL from the good-time-agency process environment (never printed).
Prints only aggregates + top-10 orphan filenames by size. No writes anywhere.
"""
import collections
import os
import re
import subprocess
import sys
import time

root = next((a for a in sys.argv[1:] if not a.startswith("--")), "/opt/good-time-agency/dist/assets")
full_text = "--full-text" in sys.argv
code_refs = "--code-refs" in sys.argv
list_out = None
if "--list-out" in sys.argv:
    _li = sys.argv.index("--list-out")
    list_out = sys.argv[_li + 1] if _li + 1 < len(sys.argv) else None
external_dirs = []
if "--external" in sys.argv:
    idx = sys.argv.index("--external")
    external_dirs = [a for a in sys.argv[idx + 1:] if not a.startswith("--")] or [
        "/var/lib/private/turbo-lead",
        "/opt/givel-leadbot",
    ]
now = time.time()

files = []  # (rel_posix, size, mtime)
for dp, _dn, fn in os.walk(root):
    for n in fn:
        p = os.path.join(dp, n)
        try:
            st = os.stat(p)
        except OSError:
            continue
        rel = os.path.relpath(p, root).replace(os.sep, "/")
        files.append((rel, st.st_size, st.st_mtime))

total_bytes = sum(s for _, s, _ in files)
print(f"assets root: {root}")
print(f"files={len(files)} bytes={total_bytes} ({total_bytes/1048576:.1f} MiB)")

by_dir = collections.Counter()
by_dir_bytes = collections.Counter()
by_ext = collections.Counter()
buckets = collections.Counter()
bucket_bytes = collections.Counter()
for rel, size, mt in files:
    top = rel.split("/")[0] if "/" in rel else "(root)"
    by_dir[top] += 1
    by_dir_bytes[top] += size
    ext = os.path.splitext(rel)[1].lower() or "(none)"
    by_ext[ext] += 1
    age_d = (now - mt) / 86400
    b = ">180d" if age_d > 180 else ("90-180d" if age_d > 90 else ("30-90d" if age_d > 30 else "<30d"))
    buckets[b] += 1
    bucket_bytes[b] += size

print("by top dir (count, MiB):")
for k, c in by_dir.most_common(10):
    print(f"  {k}: {c} files, {by_dir_bytes[k]/1048576:.1f} MiB")
print("by extension:", dict(by_ext.most_common(10)))
print("by age:")
for b in (">180d", "90-180d", "30-90d", "<30d"):
    print(f"  {b}: {buckets[b]} files, {bucket_bytes[b]/1048576:.1f} MiB")

# --- DB cross-check (read-only SELECTs via psql) ---
def service_dsn():
    if os.environ.get("DATABASE_URL"):
        return os.environ["DATABASE_URL"]
    pid = subprocess.check_output(
        ["systemctl", "show", "good-time-agency", "-p", "MainPID", "--value"], text=True
    ).strip()
    env = {}
    for e in open(f"/proc/{pid}/environ", "rb").read().split(b"\0"):
        if b"=" in e:
            k, v = e.split(b"=", 1)
            env[k.decode()] = v.decode(errors="ignore")
    return env.get("DATABASE_URL", "")


def psql(dsn, sql):
    r = subprocess.run(["psql", dsn, "-Atc", sql], capture_output=True, text=True, timeout=120)
    if r.returncode != 0:
        raise RuntimeError(r.stderr.strip()[:200])
    return r.stdout


try:
    dsn = service_dsn()
    if not dsn:
        raise RuntimeError("no DATABASE_URL")
    if full_text:
        cols_sql = (
            "SELECT table_name||'.'||column_name FROM information_schema.columns "
            "WHERE table_schema='public' AND data_type IN "
            "('text','character varying','character','jsonb','json') ORDER BY 1"
        )
    else:
        cols_sql = (
            "SELECT table_name||'.'||column_name FROM information_schema.columns "
            "WHERE table_schema='public' AND (column_name ILIKE '%photo%' OR column_name ILIKE '%image%' "
            "OR column_name ILIKE '%url%' OR column_name ILIKE '%avatar%') ORDER BY 1"
        )
    cols = psql(dsn, cols_sql).strip().splitlines()
    print(f"mode={'full-text' if full_text else 'name-filtered'} candidate columns: {len(cols)}")
    refs = set()
    path_re = re.compile(r"/assets/[^\s\"',\]\}]+")
    for tc in cols:
        table, col = tc.split(".", 1)
        where = f'"{col}"::text LIKE \'%/assets/%\'' if full_text else f'"{col}" IS NOT NULL'
        vals = psql(dsn, f'SELECT DISTINCT "{col}"::text FROM "{table}" WHERE {where}')
        for m in path_re.findall(vals):
            refs.add(m.strip())
    if external_dirs:
        ext_refs = set()
        scanned = 0
        skipped = 0
        for base in external_dirs:
            for dp, _dn, fn in os.walk(base):
                for n in fn:
                    if not n.lower().endswith((".json", ".jsonl", ".md", ".txt", ".mjs", ".js", ".csv")):
                        continue
                    p = os.path.join(dp, n)
                    try:
                        if os.path.getsize(p) > 64 * 1024 * 1024:
                            skipped += 1
                            continue
                        txt = open(p, encoding="utf-8", errors="ignore").read()
                    except OSError:
                        continue
                    scanned += 1
                    ext_refs.update(path_re.findall(txt))
        print(f"external refs: {len(ext_refs)} (files scanned={scanned} skipped_big={skipped})")
        refs |= ext_refs
    if code_refs:
        dist_root = os.path.dirname(os.path.abspath(root))
        found = set()
        for n in os.listdir(dist_root):
            if not n.lower().endswith((".html", ".js", ".css", ".wasm", ".json")):
                continue
            p = os.path.join(dist_root, n)
            if not os.path.isfile(p):
                continue
            try:
                data = open(p, "rb").read()
            except OSError:
                continue
            for m in re.findall(rb"/assets/[^\s\"',\]\}]+", data):
                found.add(m.decode("ascii", "ignore"))
        print(f"code refs: {len(found)}")
        refs |= found
    on_disk = {"/assets/" + rel for rel, _, _ in files}
    orphans = sorted(on_disk - refs, key=lambda r: -next(s for rel, s, _ in files if "/assets/" + rel == r))
    orphan_bytes = sum(s for rel, s, _ in files if "/assets/" + rel in set(orphans))
    missing = refs - on_disk
    print(f"db referenced paths: {len(refs)}")
    print(f"orphan files (on disk, not in DB): {len(orphans)} bytes={orphan_bytes} ({orphan_bytes/1048576:.1f} MiB)")
    print(f"missing files (in DB, not on disk): {len(missing)}")
    print("largest orphans:")
    sized = {"/assets/" + rel: (s, (now - mt) / 86400) for rel, s, mt in files}
    for r in orphans[:10]:
        s, age = sized[r]
        print(f"  {r} {s}B age={age:.0f}d")
    if list_out:
        cand = [r for r in orphans if r.startswith("/assets/uploads/")]
        cand_bytes = sum(sized[r][0] for r in cand)
        with open(list_out, "w", encoding="utf-8") as fh:
            for r in cand:
                s, age = sized[r]
                fh.write(f"{r}\t{s}\t{age:.0f}d\n")
        print(f"candidate list (uploads-only): {len(cand)} files {cand_bytes} bytes -> {list_out}")
except Exception as e:
    print("DB cross-check skipped:", type(e).__name__, str(e)[:160])
