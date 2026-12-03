# 📖 Yamlr Command-Line Interface (CLI) Reference Manual

**Binary:** `yamlr` (Native Rust Core)  
**Version:** v0.1.6  
**Speed Profile:** Hook (< 2s), CI (< 15s/1000 files), IDE (< 50ms)

---

## 📌 Global Synopsis

```bash
yamlr [SUBCOMMAND] [OPTIONS] [PATH]
```

### Core Subcommands Overview

| Subcommand | Primary Purpose | Default Behavior |
| :--- | :--- | :--- |
| `heal` | Autonomous manifest auto-repair | Dry-run preview (`--diff`); requires `--apply` to write |
| `scan` | Read-only static analysis & policy audit | Emits structured findings to stdout |
| `check` | Ultra-fast syntax and schema linting | Network-disabled CI gate |
| `migrate` | Targeted Kubernetes API modernization | Upgrades deprecated API groups (e.g., RBAC, Ingress) |
| `diagnose` | Forensic debug wrapper & trace export | Verbose diagnostic bundle generation |
| `catalog` | Browse embedded rule taxonomy | Displays rule definitions, severity, and gates |
| `explain` | Detailed rationale for specific rule | Prints why, k8s constraints, and safe remediation |
| `init` | Scaffold local repository configuration | Generates `.yamlr.yaml` baseline |

---

## 🛠️ Subcommand Details

### 1. `yamlr heal`
Autonomous manifest repair engine. Employs byte-span AST surgery to fix syntax, deprecations, and schema errors while preserving comments and formatting.

```bash
yamlr heal [OPTIONS] [PATH]
```

#### Key Options:
- `-a, --apply`: In-place mutation. Writes healed manifests directly to disk and records an atomic transaction entry in the workspace journal for `yamlr rollback`.
- `--crd <PATH>`: Custom Resource Definition file or directory (falls back to `.yamlr.yaml` `schemas.custom_crds_dir`).
- `--diff`: Unified colored diff preview of proposed remediations without modifying files.
- `--workspace <DIR>`: Explicit workspace root for multi-resource graph indexing (ConfigMaps, Services, Ingresses, PVCs).
- `--explain-gate`: Emits forensic pre-write schema gate evaluation details.
- `-o, --output <FORMAT>`: Output format: `text` (default), `json`, or `sarif` (GitHub Code Scanning).
- `-k, --k8s-version <VER>`: Target Kubernetes version (default: `1.36`, or `k8s_version` in `.yamlr.yaml`).
- `--helm`: Enables Go template masking for unrendered Helm charts (`{{ ... }}`).
- `--kustomize`: Reconciles Kustomize overlays and strategic merge patches.
- `--exit-zero`: Forces exit code 0 even if remediations were applied (useful for permissive pipelines).

#### Examples:
```bash
# Preview changes on a single manifest
yamlr heal --diff manifests/deployment.yaml

# Apply fixes in-place across an entire repository with cross-resource graph indexing
yamlr heal --apply --workspace . manifests/

# Generate SARIF report for GitHub Code Scanning
yamlr heal --output sarif manifests/ > report.sarif
```

---

### 2. `yamlr scan`
High-performance read-only static analysis and cross-resource policy auditing.

```bash
yamlr scan [OPTIONS] [PATH]
```

#### Key Options:
- `--workspace <DIR>`: Aggregates identities across all files to detect orphan resources and broken bindings.
- `-o, --output <FORMAT>`: Format options: `text`, `json`, `sarif`.
- `--fail-on <SEVERITY>`: Exit with code 1 if issues meet or exceed severity (`error`, `warning`, `note`, `any`, `info`, or `none`). Defaults to `error` (or `.yamlr.yaml` `fail_on`).
- `--crd <PATH>`: Optional file or directory of CRD YAML definitions (falls back to `.yamlr.yaml` `schemas.custom_crds_dir`).
- Stdin input: Read stream directly via `cat manifest.yaml | yamlr scan -`.

---

### 3. `yamlr migrate`
Targeted Kubernetes API modernization engine.

```bash
yamlr migrate [OPTIONS] [PATH]
```

#### Key Options:
- `--to <VERSION>`: Target Kubernetes version (e.g. `1.28`, `1.30`).
- `--apply`: Mutates files to modernized API schemas.
- `--dry-run`: Emits migration summary without writing to disk.

---

### 4. `yamlr check`
Ultra-fast offline validator optimized for pre-commit git hooks.

```bash
yamlr check [FILES...]
```
- Sub-50ms execution.
- Validates RFC 1123 naming, YAML grammar, and structural integrity.

---

### 5. `yamlr catalog` & `yamlr explain`
Inspect the embedded rule dictionary and understand healing mechanics.

```bash
# List all registered rules and their active status
yamlr catalog

# List loaded custom policies (.yamlr/policies/*.vap.json, *.rego) and healing stages
yamlr rules
yamlr features

# Deep dive into a specific rule
yamlr explain SEC-001
yamlr explain DEP-INGRESS
```

---

### 6. `yamlr metrics`, `vap`, `evidence`, `rpc`, & `webhook`

```bash
# Workspace health score, cross-resource topology edges, schema/deprecation counts & fix readiness
yamlr metrics . [--json]     # Aliases: stats, pulse, roi, impact

# ValidatingAdmissionPolicy export or workspace policy ingestion (.yamlr/policies/)
yamlr vap --export --name corp-security-policy
yamlr vap --ingest --file=policy.yaml

# Offline SHA-256 In-Toto SLSA v0.2 provenance & audit evidence bundle
yamlr evidence . [--json]

# Local HTTP/JSON ManifestService RPC daemon & Admission Webhook daemon (optional mTLS)
yamlr rpc --serve --port 50051
yamlr webhook --serve --port 8443 --cert cert.pem --key key.pem --client-ca ca.pem
```

---

## 🚦 Standard Process Exit Codes

| Code | State | Meaning |
| :---: | :--- | :--- |
| `0` | Clean | Success. No syntax, schema, or safety violations. |
| `1` | Findings | Scan detected policy violations or heal proposed modifications. |
| `2` | Warning | Configuration or input error. |
| `4` | Fatal Schema Regress | Healed output failed pre-write schema gate ($V_1 \setminus V_0$). Aborted fail-closed. |
| `127` | Usage Error | Invalid CLI flag or missing file argument. |

---

## ⚙️ Configuration File (`.yamlr.yaml`)

Place `.yamlr.yaml` at repository root (or generate via `yamlr init`):

```yaml
version: 1
project_type: "Kubernetes Manifests"
k8s_version: "1.36"
fail_on: "error"        # error | warning | note | any | info | none
schema_gate: "enforce"  # enforce | shadow | off
schemas:
  custom_crds_dir: "./crds"
```
