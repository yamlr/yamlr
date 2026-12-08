# Yamlr: The Kubernetes Configuration Resolution Plane

> Linters report warnings. Yamlr deterministically repairs them before they ship.

[![CI Matrix](https://github.com/yamlr/yamlr/actions/workflows/release-binaries.yml/badge.svg)](https://github.com/yamlr/yamlr/actions)
[![Release](https://img.shields.io/badge/release-v0.1.7-blue?style=flat-square)](https://github.com/yamlr/yamlr/releases/tag/v0.1.7)
[![Tests](https://img.shields.io/badge/tests-918%20Rust%20%2B%20282%20Python-brightgreen?style=flat-square)](https://github.com/yamlr/yamlr)
[![Rules](https://img.shields.io/badge/catalog-43%20deprecations%20%2B%2061%20detectors-purple?style=flat-square)](docs/HEALING_RULES.md)
[![VS Code](https://img.shields.io/badge/VS%20Code-yamlr--k8s-blue?logo=visualstudiocode)](https://marketplace.visualstudio.com/items?itemName=yamlr.yamlr-k8s)
[![Platform](https://img.shields.io/badge/platform-linux%20%7C%20macos%20%7C%20windows-blue)](https://get.yamlr.dev)
[![License](https://img.shields.io/badge/license-Proprietary%20Commercial-blue.svg)](LICENSE)

Yamlr resolves schema deviations, cross-resource topology breaks, and breaking API deprecations before manifests reach the cluster. Built on a native Rust Concrete Syntax Tree (CST) engine, Yamlr validates configurations offline against official Kubernetes OpenAPI schemas (`v1.21` through `v1.37`), preserves human comments and formatting across supported YAML forms, and delivers deterministic, idempotent auto-repairs.

---

## Quick Install

### PyPI (macOS, Linux & Windows)
```bash
pip install yamlr
```

### Homebrew (macOS & Linux)
```bash
brew install yamlr/tap/yamlr
```

### One-Line Install Script
**Linux & macOS:**
```bash
curl -fsSL https://get.yamlr.dev/install.sh | sh
```

**Windows (PowerShell):**
```powershell
irm https://get.yamlr.dev/install.ps1 | iex
```

### VS Code Extension
Install directly from the Visual Studio Marketplace or run:
```bash
code --install-extension yamlr.yamlr-k8s
```

### Container Image (GHCR)
```bash
docker run --rm -v $(pwd):/work ghcr.io/yamlr/yamlr:v0.1.7 scan /work
```

### Pre-Built Binaries
Multi-platform static binaries with SHA-256 checksums are published on [GitHub Releases](https://github.com/yamlr/yamlr/releases/tag/v0.1.7):
* **Linux:** `x86_64` (glibc / musl), `aarch64` (ARM64)
* **macOS:** Apple Silicon (`aarch64`), Intel (`x86_64`)
* **Windows:** `x86_64` (`yamlr.exe`)

---

## 5-Minute Quickstart

### 1. Audit manifests against embedded Kubernetes schemas
```bash
yamlr scan ./k8s
```
*Validates offline against pre-compiled Kubernetes OpenAPI schemas (`v1.21`–`v1.37`), with forward-compatible baseline fallback and dynamic fetch for `v1.38+`.*

### 2. Preview proposed repairs in unified color diff
```bash
yamlr heal ./k8s --diff
```
*Inspect exact proposed changes before touching disk. Zero data loss and 100% comment preservation guaranteed.*

### 3. Apply repairs in-place
```bash
yamlr heal ./k8s --apply
```
*Deterministically resolves broken selectors, typo fields, port name mismatches, deprecated API versions, and RBAC bindings.*

### 4. Format manifests according to official Kubernetes schema hierarchy
```bash
yamlr fmt -w ./k8s
```

### 5. Workspace Health Telemetry, Custom Policies & Provenance
```bash
# Real workspace health score, cross-resource topology edges & auto-fix readiness
yamlr metrics ./k8s --json       # Aliases: stats, pulse, roi, impact

# Persist ValidatingAdmissionPolicy CEL or Rego rules in .yamlr/policies/ for offline scan
yamlr vap --ingest policy.yaml
yamlr rules

# Export offline canonical SHA-256 In-Toto SLSA v0.2 provenance & audit evidence
yamlr evidence ./k8s --json

# Validate/mutate HTTP admission requests in-cluster behind a TLS proxy
yamlr webhook --port 8443 --dry-run
```

---

## 🛡️ Upstream Production Evidence

Yamlr's Concrete Syntax Tree (CST) engine is battle-tested against real-world production configurations across tier-1 CNCF repositories. Yamlr changes have been reviewed and merged upstream by project maintainers with **zero regressions, zero dropped comments, and zero spurious mutations**:

* **Prometheus Operator** ([#7810](https://github.com/prometheus-operator/prometheus-operator/pull/7810), [#7815](https://github.com/prometheus-operator/prometheus-operator/pull/7815)): Resolved ingress schema shifts and relative ExternalName trailing-dot DNS queries.
* **Rook Ceph** ([#16462](https://github.com/rook/rook/pull/16462)): Repaired volume mount specifications and storage contracts.
* **Spinnaker** ([#7084](https://github.com/spinnaker/spinnaker/pull/7084)): Fixed container lifecycle probe contracts and port misalignments.
* **Fluentd** ([#1709](https://github.com/fluent/fluentd-kubernetes-daemonset/pull/1709)): Resolved daemonset update strategies and schema deprecations.
* **Google Cloud Demos** (Microservices-demo, Container-engine-accelerators): Aligned resource constraints and port names.

👉 **Inspect the full verification dossier and merged pull requests:** [https://yamlr.dev/evidence](https://yamlr.dev/evidence)

---

## Core Production Domains Handled by Yamlr

Yamlr ships **43 API deprecation rules and 61 static detectors** backed by **56 forensic rule IDs**:

* **Cross-Resource Topology Traps (Traps 10, 11, 42, 47, 55, 68):** Mismatched Service `spec.selector` vs. Deployment pod template labels, Service `targetPort` name vs. container `containerPort` discrepancies, orphaned ConfigMap/Secret mounts, and headless Service `clusterIP` invariants.
* **API Version Deprecations & Semantic Shifts (Traps 52, 54, 76, 77):** Safe migration of retired Kubernetes APIs (`policy/v1beta1`, `networking.k8s.io/v1beta1`) with semantic guards (e.g. blocking PDB `policy/v1` upgrades when an empty selector would unintentionally match all pods in the namespace).
* **Syntax & Encoding Traps (Traps 1, 19–24, 69–75):** Tab indentation errors, unspaced colon delimiters (`memory:256Mi`), UTF-16 byte order mark (BOM) transcoding, glued boundary comments (`---#`), and multiline block scalar formatting (`|`, `>`).
* **Resource Sanity & Units (Traps 4–6, 60, 67):** Resource requests exceeding limits, fatal millibyte units (`500m` -> `500Mi`), non-standard suffixes (`1gb` -> `1Gi`), and inverted HPA replica bounds (`minReplicas > maxReplicas`).
* **Security & CIS Benchmarks (Traps 13–18, 48, 61, 65):** Enforcing non-root container UIDs, synthesizing in-memory `/tmp` `emptyDir` volumes on `readOnlyRootFilesystem: true`, pruning `/var/run/docker.sock` exposures, and normalizing `safe-to-evict` annotations.

👉 **Review the complete rule specifications:** [Master Healing Rules Catalog](docs/HEALING_RULES.md)

---

## Integrations

### Pre-Commit Hook
Enforce clean, self-healed manifests before every Git commit:

```yaml
# .pre-commit-config.yaml
repos:
  - repo: https://github.com/yamlr/yamlr
    rev: v0.1.7
    hooks:
      # Safe read-only preview (fails commit and displays diff if repairs needed)
      - id: yamlr-heal
      # To auto-repair manifests in-place before commit instead:
      # - id: yamlr-heal-apply
      - id: yamlr-scan
        args: ["--fail-on", "error"]
```

### GitHub Actions CI
Run schema audits and upload native SARIF reports to GitHub Code Scanning:

```yaml
name: Kubernetes Manifest Gate
on: [push, pull_request]

jobs:
  yamlr-audit:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Verify Manifests with Yamlr
        uses: yamlr/yamlr-action@v0.1.7
        with:
          path: ./manifests
          k8s-version: '1.36'
          output: sarif
          output-file: yamlr.sarif

      - name: Upload SARIF to GitHub Code Scanning
        uses: github/codeql-action/upload-sarif@v3
        if: always()
        with:
          sarif_file: yamlr.sarif
```

<!-- mcp-name: io.github.yamlr/yamlr -->

### Model Context Protocol (MCP) Server & AI Coding Agent Guardrails
Yamlr includes a native offline MCP server over `stdio` (`yamlr_scan`, `yamlr_heal`) so AI coding agents validate and repair Kubernetes YAML before writing manifests to disk:

- **Claude Code (1-line CLI install):**
  ```bash
  claude mcp add yamlr -- yamlr mcp
  # Or zero-install via PyPI uvx:
  claude mcp add yamlr -- uvx --from yamlr yamlr mcp
  ```
- **Cursor (`.cursor/mcp.json`):**
  ```json
  {
    "mcpServers": {
      "yamlr": { "command": "yamlr", "args": ["mcp"] }
    }
  }
  ```
- **VS Code / GitHub Copilot (`.vscode/mcp.json`):**
  ```json
  {
    "servers": {
      "yamlr": { "type": "stdio", "command": "yamlr", "args": ["mcp"] }
    }
  }
  ```

#### Ready-Made Agent Instructions (`CLAUDE.md`, `AGENTS.md`, `.cursorrules`, `.github/copilot-instructions.md`)
```markdown
## Kubernetes YAML Safety Rule
After generating or editing any Kubernetes YAML manifest, ALWAYS run `yamlr scan --fail-on error <file>` (or invoke `yamlr_scan` and `yamlr_heal` via MCP) to verify OpenAPI compatibility and preserve existing comments before finishing.
```

#### Automatic Validation Hook for Claude Code (`.claude/settings.json`)
Validate every `.yaml`/`.yml` file write/edit automatically with zero prompting:
```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "python3 -c \"import json,sys,subprocess; d=json.load(sys.stdin); p=d.get('tool_input',{}).get('file_path',''); sys.exit(subprocess.call(['yamlr','scan','--fail-on','error',p]) if p.endswith(('.yaml','.yml')) else 0)\""
          }
        ]
      }
    ]
  }
}
```

### GitOps: Argo CD & Flux
* **Argo CD:** Deploy `yamlr` as a ConfigManagementPlugin (CMP) sidecar to heal manifests dynamically prior to cluster sync.
* **Flux:** Register `yamlr` as a Kustomize post-renderer to catch and repair broken manifests in the continuous reconciliation loop.

---

## Empirical Verification & Benchmark Guarantees

| Metric | Benchmark Guarantee | Verification Status |
|:---|:---|:---|
| **Automated Test Suite** | **918 Rust (844 unit + 74 integration) + 282 Python Tests** | ✅ Passing |
| **Cataloged Rules & Detectors** | **43 API Deprecations + 61 Detectors (56 Catalog Rule IDs)** | ✅ Verified (`yamlr catalog --json`) |
| **Upstream Golden Corpus** | **4/4 Production Ecosystems (`7.79 MB`, `95` docs, `115/115` comments)** | ✅ Verified ([Report](docs/GOLDEN_CORPUS_REPORT.md)) |
| **Performance Benchmarks** | **Native Rust Engine** (no fixed latency guarantee; see [Benchmark Status](docs/benchmarks/BENCHMARK_REPORT.md)) | ⚠️ Unclaimed per policy |
| **Comment & Layout Retention** | **Byte-for-Byte CST Preservation** on supported YAML forms | ✅ Invariant Gate |
| **Idempotency Guarantee** | **Mathematical Idempotency:** $h(h(x)) == h(x)$ | ✅ Invariant Gate |

---

## 👥 Authorship & Project Leadership

Yamlr is designed, architected, and maintained by:

* **Nishar A Sunkesala** ([@nisharas](https://github.com/nisharas)) — Creator & Lead Architect  
  Contact: [nishar@yamlr.dev](mailto:nishar@yamlr.dev)

---

## 🏢 Enterprise Support & Governance

Yamlr is proprietary commercial software developed and owned by **Yamlr Inc**.
* **Free Community Tier:** Unlimited local offline scanning, formatting, single-file auto-healing, and single-repository CI/SARIF workflows (including commercial teams).
* **Team & Enterprise Licensing:** Multi-repo `fleet` orchestration, GitOps remediation bots, custom organizational rule authoring, and air-gapped CI/CD governance.

For commercial inquiries, licensing, and enterprise design partnerships:
* **Website:** [https://yamlr.dev](https://yamlr.dev)
* **Evidence Dossier:** [https://yamlr.dev/evidence](https://yamlr.dev/evidence)
* **Contact:** [contact@yamlr.dev](mailto:contact@yamlr.dev)

---

## Documentation Links

* [CLI Reference Guide](docs/CLI_REFERENCE.md)
* [Configuration Specification](docs/reference/CONFIGURATION.md)
* [Healing Rules Catalog](docs/HEALING_RULES.md)
* [Release Playbook](docs/RELEASE_PLAYBOOK.md)
* [Contributing Guide](CONTRIBUTING.md)
* [Security Policy](SECURITY.md)
* [License Terms](LICENSE)
