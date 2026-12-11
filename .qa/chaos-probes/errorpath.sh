#!/usr/bin/env bash
# Verify a missing named policy is refused before any classifier invocation.
set -u
cd "$(dirname "$0")/../.." || exit 2
for cmd in go timeout mktemp grep; do
  command -v "$cmd" >/dev/null 2>&1 || { printf 'environment gap: %s unavailable\n' "$cmd"; exit 2; }
done
work=$(mktemp -d "${TMPDIR:-/tmp}/guard-errorpath.XXXXXXXX") || { echo 'environment gap: cannot create scratch directory'; exit 2; }
pid=
cleanup() { if [ -n "$pid" ]; then kill "$pid" 2>/dev/null || :; wait "$pid" 2>/dev/null || :; fi; rm -rf "$work"; }
trap cleanup EXIT
mkdir "$work/home" || exit 2
if timeout 80 go build -o "$work/guardd" ./cmd/guardd >"$work/build.log" 2>&1; then :; else
  rc=$?; printf 'environment gap: guardd build failed (rc=%s): ' "$rc"; head -1 "$work/build.log"; [ "$rc" -eq 124 ] && exit 124; exit 2
fi
printf '{"id":"qa-control","block_at":0.9,"review_at":0.5}\n' >"$work/policy.json" || exit 2
env -i PATH="$PATH" HOME="$work/home" GUARD_TOKEN=qa-control GUARD_EGRESS_ENABLED=false \
  "$work/guardd" -policy "$work/policy.json" -serve 127.0.0.1:0 >"$work/control.log" 2>&1 &
pid=$!
ready=0
for ((i=0; i<100; i++)); do
  if grep -Fq 'guardd listening on' "$work/control.log" && grep -Fq 'policy loaded from -policy (id "qa-control"' "$work/control.log" && kill -0 "$pid" 2>/dev/null; then ready=1; break; fi
  if ! kill -0 "$pid" 2>/dev/null; then break; fi
  sleep 0.1
done
if [ "$ready" -ne 1 ]; then
  if kill -0 "$pid" 2>/dev/null; then echo 'baseline hang: valid policy did not reach listening state'; exit 124; fi
  printf 'baseline failure: valid policy did not reach listening state: '; head -3 "$work/control.log"; exit 1
fi
kill "$pid" 2>/dev/null || :; wait "$pid" 2>/dev/null || :; pid=
rm "$work/policy.json" || exit 2
if timeout 10 env -i PATH="$PATH" HOME="$work/home" GUARD_TOKEN=qa-control GUARD_EGRESS_ENABLED=false \
  "$work/guardd" -policy "$work/policy.json" -serve 127.0.0.1:0 >"$work/fault.log" 2>&1; then rc=0; else rc=$?; fi
if [ "$rc" -eq 124 ]; then echo 'hang: missing policy load exceeded 10 seconds'; exit 124; fi
if [ "$rc" -ne 0 ] && grep -Fq "policy file: open $work/policy.json: no such file or directory" "$work/fault.log" && ! grep -Fq 'guardd listening on' "$work/fault.log"; then
  printf 'missing policy rejected after green load/listen control: '; head -1 "$work/fault.log"; exit 0
fi
printf 'misbehavior: missing policy not rejected with its file error (rc=%s): ' "$rc"; head -3 "$work/fault.log"; exit 1
