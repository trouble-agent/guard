# Release readiness re-verification — 2026-10-04 (v0.1.0 era)

> **Historical record.** This document re-verifies the `v0.1.0` release as it
> stood on 2026-10-04. `v0.2.0` was subsequently cut and published on
> 2026-11-30 at commit `34a8325840761de3afafeec8b51114e73bafb0dc`; use that
> tag, not the proposed version below, for the current published artifact.

Repository: `trouble-agent/guard`
Verified HEAD: `812f092580931db80aec2837496426bf094d940a`

## v0.1.0 release status

- Local tag `v0.1.0` exists. Its commit is `11b37cfa66fd160c219356b13c7b3aba0de14f7d`.
- The same tag is present on `origin`.
- GitHub Release `v0.1.0` is published (2026-10-02 19:28:24 UTC): https://github.com/trouble-agent/guard/releases/tag/v0.1.0
- Published assets: `guard-linux-amd64.tar.gz`, `guard-linux-arm64.tar.gz`, and `checksums.txt`.

## Delta since v0.1.0

`git log v0.1.0..HEAD --oneline` contains **37 commits** in total, including merge, board, QA-cron, and documentation commits.

Applying the requested material-change rule (commit subjects beginning `feat:` or `fix:`; exclude docs, board, merge, and other commits) yields **6 material commits**:

- `fb1675c` feat: pip-installable Python client via pyproject.toml (GUARD-004)
- `fe4e96d` fix: send X-Operator-Token from Go and Python clients (REVIEW-GUARD-002)
- `b0d5492` fix: resolve guardd token from env/tokenfile instead of argv (REVIEW-GUARD-001)
- `2251470` fix: distinguish applied vs load-bearing normalizations in Result (GUARD-DF-002)
- `342afb8` fix: preserve capabilities on fail-open guard outages (GUARD-DF-001)
- `f801086` fix: guardd CLI exits rc=2 on guard_error errorpath (QA-GUARD-002)

## Proposed next version

**Propose `v0.2.0`.** The delta contains a `feat` (the pip-installable Python client), so under SemVer's backward-compatible feature rule this warrants a MINOR increment from `v0.1.0`; fixes alone would not raise the version beyond that. This is a recommendation, not authorization to cut a release.

## CI on HEAD

**Green.** The newest listed run is `ci` run [37178936396](https://github.com/trouble-agent/guard/actions/runs/37178936396), triggered by push and completed with conclusion `success`. Its `headSha` exactly matches verified HEAD `812f092580931db80aec2837496426bf094d940a`; its `ci` job also concluded `success`.

## Evidence commands

- `git tag -l 'v0.1.0'`
- `git ls-remote --tags origin 'refs/tags/v0.1.0' 'refs/tags/v0.1.0^{}'`
- `gh release list --limit 10`
- `gh release view v0.1.0 --json tagName,name,publishedAt,url,assets`
- `git log v0.1.0..HEAD --oneline`
- `git rev-list --count v0.1.0..HEAD`
- `gh run list --limit 3 --json databaseId,headSha,status,conclusion,name,workflowName,event,createdAt,url`
- `gh run view 37178936396 --json headSha,status,conclusion,jobs`

## Update 2026-10-20 — REVIEW-GUARD-004 (README notice completed)

The 2026-10-17 README notice named five of the six contract gaps and the same
day's release-notes warning named all six; two drifts remained in the repo
README itself, fixed this update:

- The notice now also names the normalization-attribution contract
  (GUARD-DF-002): the v0.1.0 tarball README documents `normalizations` as
  "why it was caught, visibly", which the current contract replaced with
  `normalizations` (what ran) vs `load_bearing_normalizations` (what drove
  the verdict).
- The Install paragraph directly below the notice claimed "Running a
  released binary is identical to a source build", contradicting the notice;
  it now states the released binary is not interchangeable with a source
  build and points at the notice for the missing contracts.
- The notice now states the tarball's bundled README is a snapshot frozen at
  tag time and cannot be corrected in place — cutting a release is an owner
  decision — so the standing warning is the v0.1.0 release notes plus this
  notice until the next tag.

## Update 2026-10-17 — released-artifact documentation gap (DOC-17)

The cut in the "Proposed next version" section above still has not happened: as
of 2026-10-17 `git ls-remote --tags origin` shows `refs/tags/v0.1.0` only, and
the newest GitHub Release is still v0.1.0 (2026-10-02T19:28:24Z). The delta has
grown from 37 commits (2026-10-04) to 135 (`git rev-list --count v0.1.0..HEAD`,
2026-10-17), so the interval between the released artifact and
`origin/main` now spans the egress kill switch (`GUARD_EGRESS_ENABLED`), the CLI
exit-code contract (`rc=2`), token precedence (`GUARD_TOKEN` env > `-tokenfile`
> `-token`) and the loopback `-serve` default, the `-channel` flag, and the Go
`net/http` fix GO-2026-6617 (SEC-GO-1269).

Because the release-cut decision belongs to the release lane (not the docs
lane), this gap is documented instead of silently carried: `README.md`'s
"Install (released binaries)" sections now carry a dated released-artifact
notice naming the missing contracts and pointing readers at the build-from-
source path, and the same notice is appended to the v0.1.0 GitHub Release
notes. Cutting v0.2.0 removes the notice and makes the tarball README current
again.
