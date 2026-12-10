#!/bin/sh
# Run at repository root while a guardd built from this checkout listens on $1.
# Example: GUARD_TOKEN=docsprobe GUARD_EGRESS_ENABLED=false <binary> -serve 127.0.0.1:18981
# Then: sh .coding-hermes/evidence/guard-ops-2026-12-10-13-29-05/reproduce.sh http://127.0.0.1:18981 docsprobe
set -u
printf 'BASE: '; git rev-parse HEAD
printf '\nCOMMAND: sed -n 460,476p README.md\n'; sed -n '460,476p' README.md
printf '\nCOMMAND: sed -n 259,276p cmd/guardd/main.go\n'; sed -n '259,276p' cmd/guardd/main.go
printf '\nCOMMAND: python3 .coding-hermes/evidence/guard-ops-2026-12-10-13-29-05/probe_http_order.py %s <test-token>\n' "$1"
python3 .coding-hermes/evidence/guard-ops-2026-12-10-13-29-05/probe_http_order.py "$1" "$2"
rc=$?; printf 'probe exit=%s\n' "$rc"
printf '\nCOMMAND: sed -n 137,146p README.md\n'; sed -n '137,146p' README.md
printf '\nCOMMAND: gh release list -R trouble-agent/guard --limit 5\n'; gh release list -R trouble-agent/guard --limit 5
rc=$?; printf 'gh exit=%s\n' "$rc"
