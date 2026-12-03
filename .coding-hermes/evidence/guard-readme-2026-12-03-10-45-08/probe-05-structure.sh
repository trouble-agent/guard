#!/usr/bin/env bash
# guard-readme tick 2026-12-03-10-45-08 — arm set 05: structure, links, anchors, citations
set -u
WT=/home/kara/.hermes/stand-in/readme/guard/tick-2026-12-03-10-45-08/wt
SCR=/home/kara/.hermes/skills/coding-hermes/coding-hermes-readme/scripts
cd "$WT" || exit 1

echo "=== arm 50: structure census (H2 vs TOC, duplicated commands, CLI table vs --help) ==="
echo "CMD: python3 $SCR/readme-structure-census.py README.md --cli-name guardd"
python3 "$SCR/readme-structure-census.py" README.md --cli-name guardd 2>&1; echo "rc=$?"

echo "=== arm 51: markdown anchors ==="
echo "CMD: python3 $SCR/check-md-anchors.py README.md"
python3 "$SCR/check-md-anchors.py" README.md 2>&1; echo "rc=$?"

echo "=== arm 52: link check (repo root subject) ==="
echo "CMD: python3 $SCR/readme-link-check.py $WT"
python3 "$SCR/readme-link-check.py" "$WT" 2>&1; echo "rc=$?"

echo "=== arm 53: linked docs exist at the published tip ==="
for p in docs/operations.md docs/ADOPTION.md docs/threshold-calibration.md docs/release-readiness-2026-10-04.md docs/audits/guard-docs-2026-10-16-19-57-44.md docs/traceability-doctrine.md connectors/README.md skills/guard-usage/SKILL.md; do
  if git cat-file -e "HEAD:$p" 2>/dev/null; then echo "OK   $p"; else echo "MISS $p"; fi
done
echo "--- connectors/README.md http-contract anchor ---"
git show HEAD:connectors/README.md | grep -n '^#\{1,4\} ' | head -20

echo "=== arm 54: Makefile VERSION lines cited by README (Makefile:2,8) ==="
sed -n '1,10p' Makefile

echo "=== arm 55: README jq-four-times claim vs docs-check recipe ==="
grep -n 'jq' Makefile | head -20

echo "=== arm 56: external release links (final URL + status) ==="
for u in "https://github.com/trouble-agent/guard/releases" "https://github.com/trouble-agent/guard/releases/tag/v0.2.0" "https://github.com/trouble-agent/guard/releases/tag/v0.1.0"; do
  echo "CMD: curl -sSL -o /dev/null -w '%{http_code} %{url_effective}' $u"
  curl -sSL -o /dev/null -w '%{http_code} %{url_effective}\n' "$u"
done

echo "=== arm 57: README Go-version claim vs go.mod (docs-check covers; direct read) ==="
grep -n '^go ' go.mod
grep -n 'Go ≥ 1.26.11\|Go 1.26.11' README.md | head -5

echo "=== arm 58: changelog heading vs README release claims ==="
grep -n '^## \[0.2.0\]\|^## \[Unreleased\]' CHANGELOG.md
grep -n 'published 2026-11-30\|published 2026-10-02' README.md

echo "=== arm set 05 complete ==="
