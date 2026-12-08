# QA provenance — guard-qa-2026-12-08-12-39-43

- Target: guard (`/home/kara/trouble-agent/guard`), canonical branch `main`.
- Tested controller SHA: `18654dee54da5ad3f54323e9428b27aeb8a0aec0`.
- Tested tree: `13da6291c738000a3d7c3522eedbde03bad547a5`.
- Agent tree before collect: `13da6291c738000a3d7c3522eedbde03bad547a5`, clean (`status --porcelain` = 0 entries).
- Tracked files: controller 375; agent 375.
- Agent/server: `36e076ea` / `bunker-drs-01`.
- Launch: 2026-12-08T12:54:37Z; terminal marker observed 2026-12-08T12:59Z.
- Agent-owned evidence: 24 rows, SHA-256 `931a09531f0a8f1568c603d7519ad2a5b79c1a6609773e413b88795ce8455969`.
- Controller-collected evidence: 28 rows, SHA-256 `60bfd69640bf10515026a405e5f8e667620f9597bd71c47cd6a563f89b82c75e`.
- Harness: `/home/kara/.hermes/scripts/bunker-qa.sh`, SHA-256 `20a6a890acc098ea2f9c486b7acf490e6900733d294feb7500e138522a8e3963`.
- Teardown: server-scoped all-status list empty; `bunker exec 36e076ea --server bunker-drs-01 -- true` returned not_found; agent key absent.

## Attempts

1. `bunker-las-02`: preflight refused before spawn because `/tmp` had 7,709,404 KiB available, below the 8 GiB floor. No agent created.
2. `bunker-drs-01`: full battery launched and collected. Two foreign batteries on that host had already emitted terminal markers and had dead launcher PIDs; they were left untouched.

## Evidence disposition

The raw harvest remains at `/home/kara/.hermes/qa/guard-qa-2026-12-08-12-39-43/cycle2/harvest/`. This committed copy retains the evidence JSONL, manifest, generated runner, completion marker, all per-cell text logs, and the lint supplement. Three generated 11 MiB `app` binaries and the redundant 18 MiB harvest tarball are excluded from Git; the raw harvest keeps them.

## Supplement

The battery's golangci-lint bootstrap downloaded a non-gzip response, so the original lint cell did not run. On the same clean agent and tested tree, a direct download of the CI-pinned golangci-lint v2.15.0 succeeded; `golangci-lint run ./...` returned rc=0 with `0 issues.` See `lint-supplement.log`.
