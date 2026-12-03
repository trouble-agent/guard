#!/usr/bin/env bash
# guard-readme tick 2026-12-03-10-45-08 — arm set 02: make targets (test, vet, lint, docs-check)
set -u
WT=/home/kara/.hermes/stand-in/readme/guard/tick-2026-12-03-10-45-08/wt
cd "$WT" || exit 1

echo "=== arm 20: make vet ==="
echo "CMD: make vet"
make vet 2>&1; echo "rc=$?"

echo "=== arm 21: make test (full suite) ==="
echo "CMD: make test"
make test 2>&1; echo "rc=$?"

echo "=== arm 22: make lint ==="
echo "CMD: make lint"
make lint 2>&1; echo "rc=$?"

echo "=== arm 23: make docs-check (README-drift gate) ==="
echo "CMD: make docs-check"
make docs-check 2>&1; echo "rc=$?"

echo "=== arm 24: live route test presence (README Testing section: skips without key/proxy) ==="
echo "CMD: go test -run TestLiveJevRoutesKnownCases -v -count=1 ./..."
go test -run TestLiveJevRoutesKnownCases -v -count=1 ./... 2>&1 | tail -25; echo "rc=${PIPESTATUS[0]}"

echo "=== arm 25: README claims CI workflow has 4 setup + 7 work steps ==="
echo "CMD: grep -c '^      - name:' .github/workflows/ci.yml"
grep -c '^      - name:' .github/workflows/ci.yml; echo "rc=$?"
echo "CMD: grep -n 'name:' .github/workflows/ci.yml | head -30"
grep -n 'name:' .github/workflows/ci.yml | head -30

echo "=== arm set 02 complete ==="
