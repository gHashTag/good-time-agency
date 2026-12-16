#!/bin/sh
# PHI LOOP visual harness: serve a local copy of dist/ with a mock Telegram
# WebApp (signed initData for a fake test user) injected after
# telegram-web-app.js, proxying /api/* to production. Deterministic local
# visual QA without CDP injection and without the stale prod SW cache.
#
# Usage:
#   ops/visual-harness.sh            # mints initData via server (scp+ssh jump)
#   PHI_INITDATA_FILE=/path/file ops/visual-harness.sh
#   PHI_INITDATA='auth_date=...' ops/visual-harness.sh
#   PHI_PORT=8932 ops/visual-harness.sh
# Then open http://127.0.0.1:${PHI_PORT:-8931}/ in a browser. Ctrl-C stops
# the server and removes the temporary serve directory.
set -eu

here=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$here"
[ -d dist ] || { echo "dist/ missing — run trunk build --release first" >&2; exit 1; }
port=${PHI_PORT:-8931}
serve=$(mktemp -d "${TMPDIR:-/tmp}/phi-serve.XXXXXX")
server_pid=""
cleanup() {
  [ -n "$server_pid" ] && kill "$server_pid" 2>/dev/null || true
  rm -rf "$serve"
}
trap cleanup EXIT INT TERM

cp -a dist/. "$serve"/
# Local dist has no assets/ (gitignored user uploads live only on the server);
# pull just the brand logo so the harness header is not a broken image.
mkdir -p "$serve/assets"
ssh -J symbiotic-team2 -o BatchMode=yes root@130.17.9.230 \
  'cat /opt/good-time-agency/dist/assets/good-time-logo.jpeg' \
  > "$serve/assets/good-time-logo.jpeg" 2>/dev/null \
  || echo "warn: logo fetch failed (broken img in harness only)" >&2

init_file="$serve/.initdata"
if [ -n "${PHI_INITDATA:-}" ]; then
  printf %s "$PHI_INITDATA" > "$init_file"
elif [ -n "${PHI_INITDATA_FILE:-}" ]; then
  cp "$PHI_INITDATA_FILE" "$init_file"
else
  scp -o ProxyJump=symbiotic-team2 -o BatchMode=yes \
    ops/mint-test-initdata.py root@130.17.9.230:/tmp/mint-test-initdata.py
  ssh -J symbiotic-team2 -o BatchMode=yes root@130.17.9.230 \
    'python3 /tmp/mint-test-initdata.py 999000111 E2E' > "$init_file"
  ssh -J symbiotic-team2 -o BatchMode=yes root@130.17.9.230 \
    'rm -f /tmp/mint-test-initdata.py' || true
fi
[ -s "$init_file" ] || { echo "empty initData — mint failed" >&2; exit 1; }

SERVE_DIR="$serve" INIT_FILE="$init_file" python3 - <<'INJECT_EOF'
import os, pathlib, re
init = pathlib.Path(os.environ["INIT_FILE"]).read_text().strip()
ts = re.search(r"auth_date=(\d+)", init).group(1)
mock = ("<script>(function(){var WA={initData:'" + init + "',initDataUnsafe:{user:{id:999000111,first_name:'E2E',username:'e2e_referral_test'},auth_date:" + ts + ",query_id:'AAE2Etest'},colorScheme:'dark',themeParams:{},viewportStableHeight:window.innerHeight,viewportHeight:window.innerHeight,isExpanded:true,platform:'tdesktop',ready:function(){},expand:function(){},close:function(){},MainButton:{text:'',color:'#ffffff',textColor:'#000000',isVisible:false,isActive:true,isProgressVisible:false,setText:function(){return this},show:function(){return this},hide:function(){return this},enable:function(){return this},disable:function(){return this},showProgress:function(){return this},hideProgress:function(){return this},setParams:function(){return this},onClick:function(){return this},offClick:function(){return this}},BackButton:{isVisible:false,show:function(){return this},hide:function(){return this},onClick:function(){return this},offClick:function(){return this}},HapticFeedback:{impactOccurred:function(){},notificationOccurred:function(){},selectionChanged:function(){}},CloudStorage:{getItem:function(k,cb){if(cb)cb(null,null)},setItem:function(k,v,cb){if(cb)cb(null,true)},removeItem:function(k,cb){if(cb)cb(null,true)},getItems:function(k,cb){if(cb)cb(null,{})}},onEvent:function(){},offEvent:function(){},sendData:function(){},openTelegramLink:function(){},openLink:function(){},showAlert:function(m){alert(m)},showConfirm:function(m,cb){if(cb)cb(true)},showPopup:function(p,cb){if(cb)cb(true)},setHeaderColor:function(){},setBackgroundColor:function(){},disableVerticalSwipes:function(){},enableVerticalSwipes:function(){},requestFullscreen:function(){},exitFullscreen:function(){},isFullscreen:false};window.Telegram=window.Telegram||{};window.Telegram.WebApp=WA;var iv=setInterval(function(){if(window.Telegram.WebApp!==WA){window.Telegram.WebApp=WA;}},17);setTimeout(function(){clearInterval(iv)},30000);})();</script>")
p = pathlib.Path(os.environ["SERVE_DIR"]) / "index.html"
lines = p.read_text(encoding="utf-8").splitlines()
out = []
done = False
in_telegram_tag = False
for l in lines:
    out.append(l)
    if done:
        continue
    if in_telegram_tag:
        if "</script>" in l:
            out.append(mock)
            done = True
            in_telegram_tag = False
        continue
    if "telegram-web-app.js" in l and "<script" in l:
        if "</script>" in l:
            out.append(mock)
            done = True
        else:
            in_telegram_tag = True
p.write_text("\n".join(out) + "\n", encoding="utf-8")
assert done, "telegram-web-app.js script tag not found in index.html"
print("mock injected")
INJECT_EOF

cat > "$serve/serve.py" <<'SERVE_EOF'
import http.server, urllib.request, urllib.error
class H(http.server.SimpleHTTPRequestHandler):
    def _proxy(self, method):
        length = int(self.headers.get("Content-Length") or 0)
        body = self.rfile.read(length) if length else None
        url = "https://good-time-agency-130-17-9-230.sslip.io" + self.path
        req = urllib.request.Request(url, data=body, method=method,
            headers={"Content-Type": self.headers.get("Content-Type", "application/json"),
                     "Accept": "application/json"})
        try:
            with urllib.request.urlopen(req, timeout=20) as r:
                data = r.read()
                self.send_response(r.status)
                self.send_header("Content-Type", r.headers.get("Content-Type", "application/json"))
                self.send_header("Content-Length", str(len(data)))
                self.end_headers(); self.wfile.write(data)
        except urllib.error.HTTPError as e:
            data = e.read()
            self.send_response(e.code)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(data)))
            self.end_headers(); self.wfile.write(data)
        except Exception:
            self.send_response(502); self.end_headers()
    def do_GET(self):
        if self.path.startswith("/api/"):
            self._proxy("GET")
            return
        import os
        rel = self.path.split("?")[0]
        if rel != "/" and not os.path.exists(self.translate_path(rel)):
            self.path = "/index.html"  # SPA fallback for Dioxus client routes
        super().do_GET()
    def do_POST(self):
        if self.path.startswith("/api/"): self._proxy("POST")
        else: self.send_response(404); self.end_headers()
    def log_message(self, *a): pass
http.server.ThreadingHTTPServer(("127.0.0.1", PORT), H).serve_forever()
SERVE_EOF
# bake the chosen port into the generated server (PHI_PORT env at runtime)
sed -i '' "s/PORT/$port/" "$serve/serve.py" 2>/dev/null || sed -i "s/PORT/$port/" "$serve/serve.py"

echo "READY http://127.0.0.1:$port/ (Ctrl-C stops)"
(cd "$serve" && exec python3 serve.py) &
server_pid=$!
# Fail loudly if the server died at bind (e.g. port already in use by a
# leftover process) instead of printing READY against a stale listener.
i=0
while [ $i -lt 30 ]; do
  if ! kill -0 "$server_pid" 2>/dev/null; then
    echo "visual-harness: server died at startup (port $port busy?)" >&2
    exit 1
  fi
  if curl -s -m 2 -o /dev/null "http://127.0.0.1:$port/"; then
    break
  fi
  i=$((i + 1))
  sleep 1
done
wait "$server_pid"
