# Friction log

Things that were confusing, missing or wrong while learning Gemara and building this demo.
Severity: High = blocked me, Medium = slowed me down, Low = small annoyance.

| # | Where | What happened | Severity | Suggested fix |
|---|-------|---------------|----------|---------------|
| 1 | `.github/workflows/evaluate.yml` (`Install CUE` step) | Running `go install cuelang.org/go/cmd/cue@v0.15.4` on `ubuntu-latest` with `actions/setup-go@v5` (`go-version: "1.25"`) failed the workflow before `scripts/evaluate.sh` could run. Switching to `cue-lang/setup-cue@v2` (`version: "v0.15.4"`) resolved it. | High | Use `cue-lang/setup-cue@v2` in the tutorial workflow example, or note why `go install` may fail on the runner. |
| 2 | Running `bash scripts/evaluate.sh` on Windows | Invoking `bash` directly in PowerShell resolved to WSL (`Bash/E_ACCESSDENIED`) instead of Git Bash (`C:\Program Files\Git\bin\bash.exe`). | Low | Mention invoking Git Bash explicitly when running from PowerShell on Windows. |
