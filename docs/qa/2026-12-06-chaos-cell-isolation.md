# QA-GUARD-011: chaos-cell fault isolation

Tested worktree tip: `96a28f0e6d66942eaf5a64acc8e6604d886737cf` (branch `wt/QA-GUARD-011`, one commit behind the locally known `origin/main`). Local Go: `go version go1.26.11 linux/amd64`; module floor: `go 1.26.11`; built binary: `guardd v0.2.0`. Bunker client: 0.3.0, commit 0422dae7, built with Go 1.26.10. The inspected deployed battery `~/.hermes/scripts/bunker-qa.sh` has SHA-256 `96f2521e820b843b69768857db99ed80818cbc5f0f717e1b558585921d3cce82`; it has no reported version number and was not modified.

## Verdicts

Both battery cells are **UNVERIFIED**, not OK. No new battery cell tokens were produced. A clean-agent run was attempted on `bunker-las-03`, after listing all agents and finding none, but creation of the dedicated `guard-qa-011-chaos` agent failed at `slice-limits`: `memory.swap.max = "max", want "0" (bar swap)`. Subsequent list and exact agent lookup showed no agent; none was left to destroy. Therefore the local manual probes below are supporting evidence, not a clean-machine battery result.

The prior battery's recorded cell tokens were `chaos-corruption OK` and `chaos-errorpath OK`; they do not establish fault isolation. Its full artifact is `/home/kara/.hermes/qa/harvest/guard-qa-2026-12-05-04-12-19/`; the actual file `qa-evidence.jsonl/qa-evidence.jsonl` has SHA-256 `a4b918006c09bdd3a7dd01e378e8de6fb4d56f3aa473c7a0e019986f25d36b90`. Those tokens are historical, not results from the current tip.

## Local current-tip probes

Full untrimmed logs and executable probe are in `/home/kara/.hermes/cache/scratch/guard-tick-2026-12-06-02-19-22/QA-GUARD-011/`. The probe used the source-built binary with an empty HOME and environment, egress enabled, empty stdin, 20-second limits for corruption and 15 seconds for the config arm. It copied the corpus into separate disposable working directories; one was cut to half its bytes and the other had `{not json` appended, as in the harness. The source worktree corpus was not edited.

* `chaos-corruption`: **UNVERIFIED**. The unmodified corpus baseline was not green: `baseline rc=2`. Both damaged copies also returned rc=2. Their logs contain no corpus parse error; the common output instead includes `"reason":"guard_error (fail-closed): no openrouter api key available"` and `"truncated":false`. Thus neither a green guardd baseline nor a post-fault corpus-specific refusal was observed. The baseline and both controls are in `baseline.log`, `corr-torn.log`, and `corr-mal.log` respectively.
* `chaos-errorpath`: **UNVERIFIED as a battery cell**; the separate manual policy probe isolated a real missing-file error without a classifier credential. Running `guardd -policy missing-policy.json` in the empty `ep` directory gave `ep rc=1` and `ep.log` contained:

  `2026/12/05 21:29:52 guardd: policy file: open missing-policy.json: no such file or directory`

  This is a modified invocation, not the generic battery invocation, so it cannot establish a current-tip battery OK token.

## Why the generic cells cannot prove the claim

The harness chooses `data/corpus/corpus.jsonl` because `calibration_test.go` mentions it, but that file's `loadCorpus` is a test helper, not a production `guardd` startup path. `cmd/guardd/main.go` resolves the optional policy and calls the classifier; it does not load the calibration corpus. A credential alone cannot make corpus corruption observable through this entrypoint. The current generic corruption grader accepts a corruption-related substring anywhere in the log; the ordinary verdict field `"truncated":false` itself matches its `truncat` pattern and can therefore make an unrelated rc=2 look like a clean corruption error. The generic errorpath probe starts the binary in an empty directory but does not provide `-policy` or `GUARD_POLICY`; default policy requires no file, and the grader accepts any nonzero application exit. No missing policy has actually been injected by that probe.

A future battery should test a real state surface consumed by the production entrypoint, with a successful same-command baseline and a fault-specific post-fault assertion, or explicitly mark this calibration corpus not applicable/unverified. The policy arm should explicitly name a missing policy and assert the corresponding path-specific error, not merely nonzero exit. Changes to the shared deployed harness are outside this worker's scope.

## Local gates

At the tested tip, `make build`, `go vet ./...`, `go test -count=1 -parallel 4 ./...`, and `make docs-check` all returned zero. These local gates do not substitute for either missing clean-agent battery cell.
