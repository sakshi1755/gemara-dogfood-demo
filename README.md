# gemara-dogfood-demo

A small dogfooding exercise for the Gemara mentorship project. It takes one initiative, the CI of a schema repository, through the full Gemara chain from design to audit.

| Gemara artifact | File |
|---|---|
| Guidance catalog | `artifacts/01-guidance.yaml` |
| Capability catalog | `artifacts/02-capabilities.yaml` |
| Threat catalog | `artifacts/03-threats.yaml` |
| Control catalog | `artifacts/04-controls.yaml` |
| Policy | `artifacts/05-policy.yaml` |
| Evaluation log | `artifacts/evaluation-log.yaml` (generated) |

## Run it

Requires Go 1.25+ and CUE v0.15.4 (`go install cuelang.org/go/cmd/cue@v0.15.4`).

    bash scripts/evaluate.sh

This validates every artifact with `cue vet` against Gemara v1.6.0, confirms that a known-bad fixture is rejected, checks that every artifact pins the schema version, and writes `artifacts/evaluation-log.yaml`. GitHub Actions runs the same script on every push.

## Scope and limits

This is a miniature modelled on a schema repository's CI. It is not the real Gemara specs or go-gemara CI. Next steps: map controls to the OSPS Baseline where it fits, add a Go SDK initiative, and write a pre-release audit process with an audit log.

See `FRICTION.md` for what was confusing along the way.
