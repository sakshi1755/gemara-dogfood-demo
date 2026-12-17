#!/usr/bin/env bash
# Runs the DEMO.CTL controls and writes a Gemara EvaluationLog.
# Run from the repository root: bash scripts/evaluate.sh
set -u

GEMARA_VERSION="${GEMARA_VERSION:-1.6.0}"
GEMARA_PKG="${GEMARA_PKG:-github.com/gemaraproj/gemara@v${GEMARA_VERSION}}"
OUT="artifacts/evaluation-log.yaml"
BAD="artifacts/fixtures/bad-control-catalog.yaml"

# file:definition pairs
ARTIFACTS=(
  "artifacts/01-guidance.yaml:#GuidanceCatalog"
  "artifacts/02-capabilities.yaml:#CapabilityCatalog"
  "artifacts/03-threats.yaml:#ThreatCatalog"
  "artifacts/04-controls.yaml:#ControlCatalog"
  "artifacts/05-policy.yaml:#Policy"
)

now() { date -u +%Y-%m-%dT%H:%M:%SZ; }
vet() { cue vet -c -d "$2" "$GEMARA_PKG" "$1"; }

# --- DEMO.CTL.C01: every artifact validates ---
c01_start=$(now); c01_result=Passed; c01_msg="All ${#ARTIFACTS[@]} artifacts are valid."
for pair in "${ARTIFACTS[@]}"; do
  f="${pair%%:*}"; d="${pair##*:}"
  if ! vet "$f" "$d" >/dev/null 2>&1; then
    c01_result=Failed; c01_msg="$f failed validation against $d."; break
  fi
done
c01_end=$(now)

# --- DEMO.CTL.C02: the bad fixture must be rejected ---
c02_start=$(now)
if vet "$BAD" '#ControlCatalog' >/dev/null 2>&1; then
  c02_result=Failed; c02_msg="The known-bad fixture passed validation, so the validator is not trustworthy."
else
  c02_result=Passed; c02_msg="The known-bad fixture was rejected as expected."
fi
c02_end=$(now)

# --- DEMO.CTL.C03: every artifact pins the validator's schema version ---
c03_start=$(now); c03_result=Passed; c03_msg="Every artifact declares gemara-version ${GEMARA_VERSION}."
for pair in "${ARTIFACTS[@]}"; do
  f="${pair%%:*}"
  if ! grep -q "gemara-version: \"${GEMARA_VERSION}\"" "$f"; then
    c03_result=Failed; c03_msg="$f does not declare gemara-version ${GEMARA_VERSION}."; break
  fi
done
c03_end=$(now)

overall=Passed
for r in "$c01_result" "$c02_result" "$c03_result"; do
  [ "$r" = Failed ] && overall=Failed
done

# Writes one evaluation block: id title requirement-text result message start end step
block() {
  cat <<YAML
  - name: "$1"
    result: $4
    message: "$5"
    control:
      reference-id: DEMO.CTL
      entry-id: $2
    assessment-logs:
      - requirement:
          reference-id: DEMO.CTL
          entry-id: $2.AR01
        description: "$3"
        result: $4
        message: "$5"
        applicability: ["main-branch"]
        steps:
          - "scripts/evaluate.sh: $9"
        steps-executed: 1
        start: $6
        end: $7
YAML
}

{
cat <<YAML
metadata:
  id: DEMO.EVALLOG
  type: EvaluationLog
  gemara-version: "${GEMARA_VERSION}"
  version: 0.1.0
  description: Results of the DEMO.CTL checks, produced by scripts/evaluate.sh.
  author:
    id: evaluate-sh
    name: scripts/evaluate.sh
    type: Software
  mapping-references:
    - id: DEMO.CTL
      title: Schema Repository CI Controls
      version: 0.1.0
result: $overall
target:
  id: gemara-dogfood-demo
  name: gemara-dogfood-demo repository
  type: Software
evaluations:
YAML
block "Validate every artifact against its schema" DEMO.CTL.C01 "Every artifact must pass cue vet against its Gemara definition." "$c01_result" "$c01_msg" "$c01_start" "$c01_end" "" "cue vet each artifact"
block "Prove the validator rejects bad input" DEMO.CTL.C02 "The known-bad fixture must fail cue vet." "$c02_result" "$c02_msg" "$c02_start" "$c02_end" "" "cue vet the bad fixture and expect failure"
block "Pin the schema version" DEMO.CTL.C03 "Every artifact must declare the validator's gemara-version." "$c03_result" "$c03_msg" "$c03_start" "$c03_end" "" "grep gemara-version in each artifact"
} > "$OUT"

# Self-check: the evaluation log must itself be a valid Gemara artifact.
if ! cue vet -c -d '#EvaluationLog' "$GEMARA_PKG" "$OUT"; then
  echo "The evaluation log is not a valid Gemara EvaluationLog." >&2
  exit 2
fi

echo "C01 $c01_result: $c01_msg"
echo "C02 $c02_result: $c02_msg"
echo "C03 $c03_result: $c03_msg"
echo "Overall: $overall (written to $OUT)"
[ "$overall" = Passed ]
