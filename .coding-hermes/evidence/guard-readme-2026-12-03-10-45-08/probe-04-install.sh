#!/usr/bin/env bash
# guard-readme tick 2026-12-03-10-45-08 — arm set 04: stranger install (fresh clone + released tarball)
set -u
OUT=/home/kara/.hermes/stand-in/readme/guard/tick-2026-12-03-10-45-08
WORK=$OUT/stranger
rm -rf "$WORK" 2>/dev/null; mkdir -p "$WORK"
cd "$WORK" || exit 1

echo "=== arm 40: fresh public clone (documented default) ==="
echo "CMD: git clone https://github.com/trouble-agent/guard.git"
git clone https://github.com/trouble-agent/guard.git 2>&1; echo "rc=$?"
cd guard || exit 1
echo "CMD: git rev-parse HEAD"; git rev-parse HEAD; echo "rc=$?"
echo "CMD: git log -1 --format='%h %cI %s'"; git log -1 --format='%h %cI %s'

echo "=== arm 41: quick-start build from the clone ==="
echo "CMD: go build -o guardd ./cmd/guardd"
go build -o guardd ./cmd/guardd 2>&1; echo "rc=$?"
TD=$(mktemp -d)
echo "CMD: env -u OPENROUTER_API_KEY HOME=$TD bash -c 'printf \"hello world\\n\" | ./guardd'"
env -u OPENROUTER_API_KEY HOME=$TD bash -c 'printf "hello world\n" | ./guardd' 2>/dev/null; echo "rc=$?"

echo "=== arm 42: released tarball install (README Install section) ==="
mkdir -p "$WORK/rel" && cd "$WORK/rel"
echo "CMD: curl -sL -o guard-linux-amd64.tar.gz https://github.com/trouble-agent/guard/releases/latest/download/guard-linux-amd64.tar.gz"
curl -sL -o guard-linux-amd64.tar.gz https://github.com/trouble-agent/guard/releases/latest/download/guard-linux-amd64.tar.gz; echo "rc=$?"
echo "CMD: curl -sL -O https://github.com/trouble-agent/guard/releases/latest/download/checksums.txt"
curl -sL -O https://github.com/trouble-agent/guard/releases/latest/download/checksums.txt; echo "rc=$?"
echo "CMD: sha256sum --ignore-missing -c checksums.txt"
sha256sum --ignore-missing -c checksums.txt; echo "rc=$?"
echo "CMD: tar tzf guard-linux-amd64.tar.gz"
tar tzf guard-linux-amd64.tar.gz; echo "rc=$?"
echo "CMD: tar xzf guard-linux-amd64.tar.gz"
tar xzf guard-linux-amd64.tar.gz; echo "rc=$?"
TD2=$(mktemp -d)
echo "CMD: env -u OPENROUTER_API_KEY HOME=$TD2 ./guardd -pretty -content \"hello, world\""
env -u OPENROUTER_API_KEY HOME=$TD2 ./guardd -pretty -content "hello, world" 2>&1; echo "rc=$?"
echo "CMD: ./guardd -version"
./guardd -version; echo "rc=$?"

echo "=== arm 43: released binary vs source build contract note — released binary -version ==="
echo "(recorded above; README claims released binaries print the tag)"

echo "=== arm set 04 complete ==="
