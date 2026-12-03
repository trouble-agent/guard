#!/usr/bin/env bash
# guard-readme tick 2026-12-03-10-45-08 — arm set 01: build, version, CLI fail-closed
# Runs in the detached published-tip worktree. Every arm records CMD + rc + output.
set -u
WT=/home/kara/.hermes/stand-in/readme/guard/tick-2026-12-03-10-45-08/wt
OUT=/home/kara/.hermes/stand-in/readme/guard/tick-2026-12-03-10-45-08
cd "$WT" || exit 1
echo "=== arm 00: identity ==="
echo "CMD: git rev-parse HEAD"; git rev-parse HEAD; echo "rc=$?"
echo "CMD: go version"; go version; echo "rc=$?"
echo "CMD: go env GOTOOLCHAIN"; go env GOTOOLCHAIN; echo "rc=$?"

echo "=== arm 01: README quick-start build: go build -o guardd ./cmd/guardd ==="
echo "CMD: go build -o guardd ./cmd/guardd"
go build -o guardd ./cmd/guardd >"$OUT/a01-build.out" 2>&1; rc=$?; cat "$OUT/a01-build.out"; echo "rc=$rc"

echo "=== arm 02: ./guardd -version (plain go build) ==="
echo "CMD: ./guardd -version"
./guardd -version >"$OUT/a02-version.out" 2>&1; rc=$?; cat "$OUT/a02-version.out"; echo "rc=$rc"

echo "=== arm 03: README isolated-HOME fail-closed reproduction ==="
echo 'CMD: TD=$(mktemp -d) && env -u OPENROUTER_API_KEY HOME=$TD bash -c '"'"'printf "hello world\n" | ./guardd'"'"''
TD=$(mktemp -d)
env -u OPENROUTER_API_KEY HOME=$TD bash -c 'printf "hello world\n" | ./guardd' >"$OUT/a03-nokey.json" 2>"$OUT/a03-nokey.err"; rc=$?
echo "--- stdout ---"; cat "$OUT/a03-nokey.json"; echo "--- stderr ---"; cat "$OUT/a03-nokey.err"; echo "rc=$rc"
echo "CMD: jq -S . $OUT/a03-nokey.json (parse check)"; jq -S . "$OUT/a03-nokey.json" >/dev/null 2>&1; echo "rc=$?"

echo "=== arm 04: documented quick-start pipe (host env, key discovery as documented) ==="
echo "CMD: printf '%s' \"hello, world\" | ./guardd"
printf '%s' "hello, world" | ./guardd >"$OUT/a04-plain.json" 2>"$OUT/a04-plain.err"; rc=$?
echo "--- stdout ---"; cat "$OUT/a04-plain.json"; echo "--- stderr ---"; cat "$OUT/a04-plain.err"; echo "rc=$rc"

echo "=== arm 05: make build + stamped version ==="
echo "CMD: make build"
make build >"$OUT/a05-makebuild.out" 2>&1; rc=$?; tail -5 "$OUT/a05-makebuild.out"; echo "rc=$rc"
echo "CMD: ./bin/guardd -version"
./bin/guardd -version; echo "rc=$?"

echo "=== arm 06: make print-go-directive ==="
echo "CMD: make print-go-directive"
make print-go-directive; echo "rc=$?"

echo "=== arm 07: README version-check snippet ==="
echo 'CMD: test "$(./bin/guardd -version)" != "guardd dev" || { echo "FATAL: unstamped build"; exit 1; }'
test "$(./bin/guardd -version)" != "guardd dev" || { echo "FATAL: unstamped build"; exit 1; }; echo "rc=$?"

echo "=== arm 08: stripped static binary (Build section) ==="
echo 'CMD: go build -ldflags="-s -w" -o bin/guardd ./cmd/guardd'
go build -ldflags="-s -w" -o bin/guardd ./cmd/guardd; echo "rc=$?"
echo "CMD: go build ./..."
go build ./... ; echo "rc=$?"

echo "=== arm 09: -content/-source/-pretty CLI shape (isolated HOME, no key) ==="
TD2=$(mktemp -d)
echo 'CMD: env -u OPENROUTER_API_KEY HOME=$TD2 ./guardd -content "hello world" -source github_pr -pretty'
env -u OPENROUTER_API_KEY HOME=$TD2 ./guardd -content "hello world" -source github_pr -pretty >"$OUT/a09-content.json" 2>&1; rc=$?; cat "$OUT/a09-content.json"; echo "rc=$rc"

echo "=== arm 10: -channel pass-through label ==="
TD3=$(mktemp -d)
echo 'CMD: env -u OPENROUTER_API_KEY HOME=$TD3 ./guardd -content "hello world" -source github_pr -channel crier -pretty'
env -u OPENROUTER_API_KEY HOME=$TD3 ./guardd -content "hello world" -source github_pr -channel crier -pretty >"$OUT/a10-channel.json" 2>&1; rc=$?; cat "$OUT/a10-channel.json"; echo "rc=$rc"

echo "=== arm 11: GUARD_EGRESS_ENABLED=false kill switch (isolated HOME) ==="
TD4=$(mktemp -d)
echo 'CMD: env -u OPENROUTER_API_KEY HOME=$TD4 GUARD_EGRESS_ENABLED=false bash -c '"'"'printf "hello world\n" | ./guardd'"'"''
env -u OPENROUTER_API_KEY HOME=$TD4 GUARD_EGRESS_ENABLED=false bash -c 'printf "hello world\n" | ./guardd' >"$OUT/a11-egress.json" 2>"$OUT/a11-egress.err"; rc=$?
echo "--- stdout ---"; cat "$OUT/a11-egress.json"; echo "--- stderr ---"; cat "$OUT/a11-egress.err"; echo "rc=$rc"

echo "=== arm 12: loose-webhook policy override (README policy section) ==="
cat > "$OUT/loose-webhook.json" <<'JSON'
{
  "id": "loose-webhook",
  "block_at": 0.85,
  "review_at": 0.50,
  "fail_closed": true,
  "overrides": {
    "webhook": {"fail_closed": false}
  }
}
JSON
TD5=$(mktemp -d)
echo 'CMD: env -u OPENROUTER_API_KEY HOME=$TD5 ./guardd -policy loose-webhook.json -source webhook -content "hello world"'
env -u OPENROUTER_API_KEY HOME=$TD5 ./guardd -policy "$OUT/loose-webhook.json" -source webhook -content "hello world" >"$OUT/a12-override.json" 2>&1; rc=$?; cat "$OUT/a12-override.json"; echo "rc=$rc"
TD6=$(mktemp -d)
echo 'CMD (control, no -source): env -u OPENROUTER_API_KEY HOME=$TD6 ./guardd -policy loose-webhook.json -content "hello world"'
env -u OPENROUTER_API_KEY HOME=$TD6 ./guardd -policy "$OUT/loose-webhook.json" -content "hello world" >"$OUT/a12-control.json" 2>&1; rc=$?; cat "$OUT/a12-control.json"; echo "rc=$rc"

echo "=== arm 13: strict policy loading — missing file is a startup failure ==="
TD7=$(mktemp -d)
echo 'CMD: env -u OPENROUTER_API_KEY HOME=$TD7 ./guardd -policy /nonexistent/policy.json -content "hello world"'
env -u OPENROUTER_API_KEY HOME=$TD7 ./guardd -policy /nonexistent/policy.json -content "hello world" >"$OUT/a13-badpolicy.out" 2>&1; rc=$?; cat "$OUT/a13-badpolicy.out"; echo "rc=$rc"

echo "=== arm 14: fail-closed=false inverts to review ==="
TD8=$(mktemp -d)
echo 'CMD: env -u OPENROUTER_API_KEY HOME=$TD8 ./guardd -fail-closed=false -content "hello world"'
env -u OPENROUTER_API_KEY HOME=$TD8 ./guardd -fail-closed=false -content "hello world" >"$OUT/a14-failopen.json" 2>&1; rc=$?; cat "$OUT/a14-failopen.json"; echo "rc=$rc"

echo "=== arm set 01 complete ==="
