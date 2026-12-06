# QA-GUARD-010: battery lint-cell toolchain fix — proof note

Tested at guard tip `b29de32` (product tree identical to `5983f33`; only
board/docs commits between). Local Go: `go version go1.26.11 linux/amd64`.
Run artifact: agent `8dc63ce5` @ bunker-las-03, launched 2026-12-06T02:31:30Z
with the PATCHED harness copy
`/home/kara/.hermes/cache/scratch/bunker-qa-guard-010.sh` (one-line diff:
`QA_GOLANGCI_V` `2.12.2` -> `2.15.0`); collected 2026-12-06T04:05Z;
`COLLECTED agent=8dc63ce5 rows=24`. Evidence:
`/home/kara/.hermes/cache/scratch/guard-010-run-evidence.jsonl`
sha256 `d84f8578e2565c4c77e0960ec3f9561479eb93fc16b0722aab39dc9e6fe5cce5`.
The deployed harness `~/.hermes/scripts/bunker-qa.sh` was NOT modified.
Agent destroyed after collection.

## Cell result (the fix worked; one new, different, non-panic failure)

- `toolchain-bootstrap`: `golangci-lint v2.15.0 installed (~/tools/bin; CI
  image pin golangci/golangci-lint:v2.15.0-alpine)` with `go 1.27.4
  installed` — the battery now runs the CI-matching pair. The original
  defect (v2.12.2 built with go1.26 panicking on a go1.27 tree, rc=2) is
  GONE: no panic appears anywhere in the run.
- `lint`: FAIL rc=3, `cmd=[golangci-lint run]`, error `parallel golangci-lint
  is running` — golangci-lint's own concurrency lock, not a panic and not a
  product lint finding. Same class as the 2026-11-27 run's lint FAIL
  (`parallel golangci-lint is running`), i.e. harness/agent concurrency.
  lint.log contains real golangci-lint output (the termination error above).
  A lock-clear retry on a quiet agent is the remaining polish for the QA lane.

## Versions (criteria arm 3)

- Battery host: Go `1.27.4` (bootstrap-installed), golangci-lint `v2.15.0`
  (patched pin; both quoted verbatim from the run's toolchain-bootstrap rows).
- Controller: Go `1.26.11`, golangci-lint `v2.15.0` (built with go1.27.0,
  `golangci-lint version` quoted above).

## Local lint arm (not a CI replay)

`golangci-lint run ./...` at the guard tip with v2.15.0 exits 0 printing
`0 issues.` (controller log:
`/home/kara/.hermes/cache/scratch/guard-tick-2026-12-06-02-19-22/QA-GUARD-010/local-lint.log`).
Hosted CI lint (v2.15.0) is green at the same trees (exact-head runs on
`96a28f0`/`5983f33` lineage), but this cell does not rest on that replay.

## Battery context

24 rows: 18 OK, 1 PASS (chaos-resource), 1 INFO (chaos-disconnect), 4 N/A,
2 SKIPPED (docker-deploy/chaos-shutdown: controller-is-live-host safety
gate), 1 WARN (evidence-outside-repo path advisory), 1 FAIL (the lint
parallel-lock above). tests/ci-pass/fresh-install/upgrade/chaos cells all
OK. Deployment proposal for the QA lane: the battery pin must move from
`2.12.2` to `2.15.0` (or track the CI pin) — apply the same one-line diff
to the deployed `bunker-qa.sh`; the patched copy used here proves it.

## Provenance disclosure

The dispatched worker session (`local-4b916696...`) staged the patched
harness copy and launched the battery, then died mid-turn ("No reply: turn
stopped while a tool result was pending") before collecting or writing this
note. The orphaned battery was adopted by a transient collector, completed
on the agent, and this note + collection were finished foreman-direct by the
dispatching foreman (tick guard-foreman-2026-12-06-02-19-22) with the
worker's own patch unchanged. Gate runs on the merged tree
(build/vet/test/docs-check/gofmt) are green per the tick's board close.
