#!/usr/bin/env bash
# guard-readme tick 2026-12-03-10-45-08 — arm set 03: HTTP contract on a throwaway daemon
set -u
WT=/home/kara/.hermes/stand-in/readme/guard/tick-2026-12-03-10-45-08/wt
OUT=/home/kara/.hermes/stand-in/readme/guard/tick-2026-12-03-10-45-08
cd "$WT" || exit 1
TD=$(mktemp -d)
SRV_PID=""
cleanup() { [ -n "$SRV_PID" ] && kill "$SRV_PID" 2>/dev/null; }
trap cleanup EXIT

echo "=== arm 30: serve without token refuses to start ==="
echo "CMD: env -u OPENROUTER_API_KEY HOME=$TD ./guardd -serve :8769"
env -u OPENROUTER_API_KEY HOME=$TD ./guardd -serve :8769 >"$OUT/a30-notoken.out" 2>&1; rc=$?
cat "$OUT/a30-notoken.out"; echo "rc=$rc"

echo "=== arm 31: -tokenfile with group-readable file is refused ==="
echo "s3cr3t" > "$OUT/guard.token"; chmod 0644 "$OUT/guard.token"
echo "CMD: env -u OPENROUTER_API_KEY HOME=$TD ./guardd -serve :8769 -tokenfile $OUT/guard.token"
env -u OPENROUTER_API_KEY HOME=$TD ./guardd -serve :8769 -tokenfile "$OUT/guard.token" >"$OUT/a31-tokenfile.out" 2>&1; rc=$?
cat "$OUT/a31-tokenfile.out"; echo "rc=$rc"
chmod 0600 "$OUT/guard.token"
echo "CMD: same with 0600 -> should start; probe then kill"
env -u OPENROUTER_API_KEY HOME=$TD ./guardd -serve :8769 -tokenfile "$OUT/guard.token" >"$OUT/a31b-tokenfile-ok.out" 2>&1 &
SRV_PID=$!
sleep 1.5
ss -ltnp 2>/dev/null | grep 8769 || echo "no listener on 8769"
kill "$SRV_PID" 2>/dev/null; wait "$SRV_PID" 2>/dev/null; SRV_PID=""
cat "$OUT/a31b-tokenfile-ok.out"

echo "=== arm 32: documented quick-start serve + full /check contract ==="
echo "CMD: env -u OPENROUTER_API_KEY HOME=$TD GUARD_TOKEN=s3cr3t ./guardd -serve :8768"
env -u OPENROUTER_API_KEY HOME=$TD GUARD_TOKEN=s3cr3t ./guardd -serve :8768 >"$OUT/a32-serve.log" 2>&1 &
SRV_PID=$!
sleep 1.5
echo "--- listener identity ---"; ss -ltnp 2>/dev/null | grep 8768
echo "--- startup log ---"; cat "$OUT/a32-serve.log"

probe() { # label, then curl args...
  local label=$1; shift
  echo "CMD: curl -s -o body -w '%{http_code}' $*"
  curl -s -o "$OUT/a32-body.txt" -w '%{http_code}' "$@" > "$OUT/a32-code.txt" 2>&1
  echo "http_code=$(cat "$OUT/a32-code.txt") body=$(cat "$OUT/a32-body.txt")"
}

echo "--- GET /healthz (no header) ---"; probe healthz http://127.0.0.1:8768/healthz
echo "--- GET /health (no header) ---"; probe health http://127.0.0.1:8768/health
echo "--- POST /check no token ---"; probe notoken -X POST http://127.0.0.1:8768/check -d '{"source":"inbox","content":"hi"}'
echo "--- POST /check wrong token ---"; probe wrongtoken -X POST -H 'X-Operator-Token: wrong' http://127.0.0.1:8768/check -d '{"source":"inbox","content":"hi"}'
echo "--- GET /check with token (method) ---"; probe method -H 'X-Operator-Token: s3cr3t' http://127.0.0.1:8768/check
echo "--- POST /check malformed JSON ---"; probe badjson -X POST -H 'X-Operator-Token: s3cr3t' http://127.0.0.1:8768/check -d '{not json'
echo "--- POST /check empty content ---"; probe nocontent -X POST -H 'X-Operator-Token: s3cr3t' http://127.0.0.1:8768/check -d '{"source":"inbox"}'
echo "--- POST /check valid, no key -> errored verdict with HTTP 200 ---"; probe valid -X POST -H 'X-Operator-Token: s3cr3t' http://127.0.0.1:8768/check -d '{"source":"inbox","channel":"crier","content":"hello world"}'

echo "--- 8 MiB boundary ---"
head -c 8388608 /dev/zero > "$OUT/body-8mib.bin"
head -c 8388609 /dev/zero > "$OUT/body-8mib-plus1.bin"
echo "CMD: curl --data-binary @body-8mib.bin (exactly 8 MiB -> accepted, JSON parse 400 expected)"
curl -s -o "$OUT/a32-body.txt" -w '%{http_code}' -X POST -H 'X-Operator-Token: s3cr3t' -H 'Content-Type: application/json' --data-binary @"$OUT/body-8mib.bin" http://127.0.0.1:8768/check > "$OUT/a32-code.txt"
echo "http_code=$(cat "$OUT/a32-code.txt") body=$(head -c 200 "$OUT/a32-body.txt")"
echo "CMD: curl --data-binary @body-8mib-plus1.bin (8 MiB + 1 -> 413)"
curl -s -o "$OUT/a32-body.txt" -w '%{http_code}' -X POST -H 'X-Operator-Token: s3cr3t' -H 'Content-Type: application/json' --data-binary @"$OUT/body-8mib-plus1.bin" http://127.0.0.1:8768/check > "$OUT/a32-code.txt"
echo "http_code=$(cat "$OUT/a32-code.txt") body=$(head -c 200 "$OUT/a32-body.txt")"

echo "=== arm 33: bind conflict -> no false-green banner, exit 1 ==="
echo "CMD: env -u OPENROUTER_API_KEY HOME=$TD GUARD_TOKEN=s3cr3t ./guardd -serve :8768 (second instance)"
env -u OPENROUTER_API_KEY HOME=$TD GUARD_TOKEN=s3cr3t ./guardd -serve :8768 >"$OUT/a33-bind.out" 2>&1; rc=$?
cat "$OUT/a33-bind.out"; echo "rc=$rc"

kill "$SRV_PID" 2>/dev/null; wait "$SRV_PID" 2>/dev/null; SRV_PID=""
sleep 0.5; ss -ltn | grep 8768 || echo "8768 closed after kill"

echo "=== arm 34: -token in argv warns to stderr ==="
env -u OPENROUTER_API_KEY HOME=$TD ./guardd -serve :8769 -token s3cr3t >"$OUT/a34-argvtoken.out" 2>&1 &
SRV_PID=$!
sleep 1.2; kill "$SRV_PID" 2>/dev/null; wait "$SRV_PID" 2>/dev/null; SRV_PID=""
cat "$OUT/a34-argvtoken.out"

echo "=== arm 35: GUARD_POLICY serve with webhook override over HTTP ==="
cat > "$OUT/policy.json" <<'JSON'
{
  "id": "quick-start",
  "block_at": 0.85,
  "review_at": 0.50,
  "fail_closed": true,
  "overrides": {
    "webhook": {"block_at": 0.55, "review_at": 0.40}
  }
}
JSON
env -u OPENROUTER_API_KEY HOME=$TD GUARD_TOKEN=s3cr3t GUARD_POLICY="$OUT/policy.json" ./guardd -serve :8768 >"$OUT/a35-serve.log" 2>&1 &
SRV_PID=$!
sleep 1.5
echo "--- startup log ---"; cat "$OUT/a35-serve.log"
echo "--- POST /check source=webhook (override row) ---"
curl -s -X POST -H 'X-Operator-Token: s3cr3t' http://127.0.0.1:8768/check -d '{"source":"webhook","content":"hello world"}'; echo
echo "--- POST /check source=inbox (base bands) ---"
curl -s -X POST -H 'X-Operator-Token: s3cr3t' http://127.0.0.1:8768/check -d '{"source":"inbox","content":"hello world"}'; echo
kill "$SRV_PID" 2>/dev/null; wait "$SRV_PID" 2>/dev/null; SRV_PID=""

echo "=== arm 36: GUARD_EGRESS_ENABLED=false serve warning ==="
env -u OPENROUTER_API_KEY HOME=$TD GUARD_TOKEN=s3cr3t GUARD_EGRESS_ENABLED=false ./guardd -serve :8768 >"$OUT/a36-serve.log" 2>&1 &
SRV_PID=$!
sleep 1.5
echo "--- startup log ---"; cat "$OUT/a36-serve.log"
echo "--- POST /check -> egress-disabled error verdict ---"
curl -s -X POST -H 'X-Operator-Token: s3cr3t' http://127.0.0.1:8768/check -d '{"source":"inbox","content":"hello world"}'; echo
kill "$SRV_PID" 2>/dev/null; wait "$SRV_PID" 2>/dev/null; SRV_PID=""
sleep 0.5; ss -ltn | grep 8768 || echo "8768 closed at end"

echo "=== arm set 03 complete ==="
