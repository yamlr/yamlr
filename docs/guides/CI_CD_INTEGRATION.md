# CI/CD Integration & Automated Gating

Run Yamlr locally on developer laptops, in Git pre-commit hooks, and in CI pipelines with deterministic exit codes and OASIS SARIF 2.1.0 output.

---

## 1. Exit Codes

Every native Yamlr command returns consistent POSIX exit codes:

| Exit Code | Meaning | CI Behavior |
|:--|:--|:--|
| **`0`** | Clean / Succeeded | No policy violations above `--fail-on` threshold (or `--exit-zero` enabled). |
| **`1`** | Violations or Pending Diff | Violations meet/exceed `--fail-on`, `diff` / preview `heal` found changes, or entitlement missing. |
| **`2`** | Syntax Error | Malformed YAML syntax detected when input fails to parse. |
| **`3`** | Usage or Configuration Error | Invalid CLI flag, unknown option, invalid port/version, or bad `.yamlr.yaml`. |
| **`4`** | System / I/O Fault | Unreadable target path, missing file, or filesystem write failure. |

---

## 2. Controlling Severity Thresholds (`--fail-on` & `--exit-zero`)

```bash
# Fail build on CRITICAL and ERROR violations (default)
yamlr scan ./manifests --fail-on error

# Strict mode: also fail on WARNING findings (e.g. soft deprecations, missing limits)
yamlr scan ./manifests --fail-on warning

# Hyper-strict: fail on informational / note findings
yamlr scan ./manifests --fail-on info

# Advisory / onboarding mode: always exit 0 while producing SARIF
yamlr scan ./manifests --exit-zero --sarif -f yamlr-results.sarif
```

---

## 3. Git Pre-Commit Integration

### Built-in Native Git Hook
```bash
yamlr install --git-hook
```

### Python `pre-commit` Framework
Add Yamlr to `.pre-commit-config.yaml`:

```yaml
repos:
  - repo: https://github.com/yamlr/yamlr
    rev: v0.1.7
    hooks:
      # Safe read-only preview (fails commit if repairs needed)
      - id: yamlr-heal
      # Or apply repairs automatically:
      # - id: yamlr-heal-apply
      - id: yamlr-scan
        args: ["--fail-on", "error"]
      - id: yamlr-fmt
        args: ["--write"]
```

---

## 4. GitHub Actions Workflow (SARIF + Code Scanning)

```yaml
name: Kubernetes Manifest Gate

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  yamlr-audit:
    name: Audit K8s Manifests
    runs-on: ubuntu-latest
    permissions:
      security-events: write
      contents: read

    steps:
      - uses: actions/checkout@v4

      - name: Run Yamlr Scan (SARIF)
        uses: yamlr/yamlr-action@v0.1.7
        with:
          path: ./manifests
          k8s-version: "1.36"
          fail-on: error
          output: sarif
          output-file: yamlr-results.sarif

      - name: Upload SARIF to GitHub Code Scanning
        if: always()
        uses: github/codeql-action/upload-sarif@v3
        with:
          sarif_file: yamlr-results.sarif
          category: yamlr-k8s
```

---

## 5. GitLab CI / Generic Docker Pipeline

```yaml
stages:
  - test

yamlr-manifest-gate:
  stage: test
  image: ghcr.io/yamlr/yamlr:v0.1.7
  script:
    - yamlr doctor
    - yamlr scan ./manifests --k8s-version 1.36 --fail-on error -o text
    - yamlr scan ./manifests --k8s-version 1.36 -o sarif -f yamlr-results.sarif --exit-zero
  artifacts:
    reports:
      codequality: yamlr-results.sarif
    when: always
```

---

## 6. Metrics & OpenTelemetry Export

Emit workspace health metrics in CI or for observability pipelines:

```bash
# JSON metrics summary for pipelines
yamlr metrics ./manifests --json

# Prometheus / OpenTelemetry exposition format
yamlr scan ./manifests --otel
yamlr idp-export ./manifests --format prometheus
```
