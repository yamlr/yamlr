# Yamlr CLI Reference

Use the `yamlr` CLI to inspect, format, migrate, and repair Kubernetes YAML manifests locally or in CI pipelines.

---

## Global Usage & Syntax

```bash
yamlr <COMMAND> [OPTIONS] [PATH]
yamlr [PATH]   # Shorthand for `yamlr scan [PATH]`
```

### What `[PATH]` Means
Most commands operate on an optional `[PATH]` argument. You can pass:
* **A single YAML file:** `yamlr scan ./manifests/deployment.yaml`
* **A directory** (scanned recursively for `.yaml` and `.yml` files): `yamlr scan ./manifests`
* **Standard input (`-`)** (on `scan` and `fmt`): `cat deployment.yaml | yamlr scan -`
* **Nothing omitted:** defaults to `.` (the current working directory), e.g., `yamlr scan` runs on `.`

### Argument Conventions
* Options can appear before or after `[PATH]` (`yamlr scan ./k8s -k 1.36` or `yamlr scan -k 1.36 ./k8s`).
* Both `--option value` and `--option=value` work.
* Use `--` to end flag parsing if a file or directory name starts with `-`.
* Run `yamlr <command> --help` in your terminal for quick flag reminders.

---

## Process Exit Codes

| Code | Name | Meaning |
|:--|:--|:--|
| **`0`** | `EXIT_SUCCESS` | Clean run or successful repair (or `--exit-zero` was passed). |
| **`1`** | `EXIT_VIOLATIONS` | Violations exceeded `--fail-on`, diff/preview found pending changes, or entitlement missing. |
| **`2`** | `EXIT_SYNTAX_ERROR` | Malformed YAML syntax detected when input fails to parse. |
| **`3`** | `EXIT_CONFIG_ERROR` | Invalid CLI flag, unknown option, unsupported format, or invalid `.yamlr.yaml`. |
| **`4`** | `EXIT_SYSTEM_ERROR` | Unreadable file/directory or filesystem I/O error. |

---

## Command Index

* **Inspection & Validation:** [`scan` (`lint`)](#scan--lint), [`check`](#check), [`audit`](#audit), [`catalog`](#catalog), [`explain`](#explain), [`rules`](#rules), [`graph`](#graph), [`drift`](#drift), [`metrics` (`roi`, `impact`, `pulse`, `stats`)](#metrics--roi--impact--pulse--stats)
* **Healing, Formatting & Migration:** [`heal` (`fix`)](#heal--fix), [`diff`](#diff), [`fmt`](#fmt), [`migrate`](#migrate), [`secure`](#secure), [`rollback` (`restore`)](#rollback--restore)
* **Workspace, Schema & Policy:** [`init`](#init), [`schema`](#schema), [`vap` (`export-vap`)](#vap--export-vap), [`baseline`](#baseline), [`admin`](#admin)
* **Fingerprinting, Signing & Compliance:** [`dna`](#dna), [`sign`](#sign), [`verify`](#verify), [`evidence`](#evidence), [`idp-export`](#idp-export)
* **Fleet, Editor & Admission Integration:** [`fleet`](#fleet), [`watch`](#watch), [`mcp`](#mcp), [`lsp`](#lsp), [`webhook`](#webhook), [`rpc` (`service`, `daemon`)](#rpc--service--daemon)
* **Setup, Licensing & Help:** [`install`](#install), [`completion`](#completion), [`auth`](#auth), [`subscribe`](#subscribe), [`upgrade`](#upgrade), [`doctor` (`diagnose`)](#doctor--diagnose), [`guide`](#guide), [`manual` (`man`)](#manual--man), [`demo`](#demo), [`features`](#features), [`status`](#status), [`legal`](#legal), [`welcome`](#welcome), [`version`](#version), [`help`](#help)

---

## Inspection & Validation Commands

### `scan` (`lint`)
Audit Kubernetes YAML files, directories, Helm charts, Kustomize overlays, or OCI layer tarballs offline. Read-only — never modifies files on disk.

**Syntax:**
```bash
yamlr scan [OPTIONS] [PATH]
```

**Options:**
* `[PATH]`: Manifest file, directory (default `.`), or `-` for stdin.
* `--workspace <DIR>` *(alias `--workspace-dir`)*: Workspace root directory for cross-resource identity indexing.
* `-k, --k8s-version <VERSION>` *(alias `--kube-version`)*: Target Kubernetes version (`1.21`–`1.37`, default `1.36`).
* `-o, --output <FORMAT>`: Report format (`text`, `json`, or `sarif`).
* `-f, --output-file <PATH>`: Write output report to a file instead of stdout.
* `-j, --json`: Shorthand for `--output json`.
* `--sarif`: Shorthand for `--output sarif` (OASIS SARIF v2.1.0).
* `--fail-on <SEVERITY>`: Severity threshold that triggers exit code `1` (`error`, `warning`, `note`, `info`, `any`, `none`; default `error`).
* `--crd <PATH>`: Path to CRD YAML file or directory for Custom Resource validation.
* `--helm`: Render Helm chart templates before scanning (mutually exclusive with `--kustomize` and `--oci-layer`).
* `--kustomize`: Render Kustomize overlay before scanning.
* `--oci-layer <PATH>`: Scan manifests extracted from an OCI image layer tarball.
* `-w, --watch`: Continuously re-scan on file changes.
* `-q, --quiet`: Suppress progress banners.
* `--exit-zero`: Return exit code `0` even when violations are found.
* `--otel` *(alias `--export-metrics`)*: Export Prometheus/OpenTelemetry metrics.
* `--push-telemetry` / `--no-telemetry` *(alias `--disable-telemetry`)*: Control opt-in telemetry behavior.

**Examples:**
```bash
# Audit all manifests in ./manifests against Kubernetes 1.36
yamlr scan ./manifests

# Export SARIF report for GitHub Code Scanning
yamlr scan ./manifests --sarif -f yamlr.sarif

# Scan a rendered Helm chart with local CRDs
yamlr scan ./charts/web --helm --crd ./crds --fail-on warning
```

---

### `check`
Lightweight validation check against a target Kubernetes schema version and severity gate.

**Syntax:**
```bash
yamlr check [OPTIONS] [PATH]
```

**Options:**
* `[PATH]`: Manifest file or directory (default `.`).
* `-k, --k8s-version <VERSION>` *(alias `--kube-version`)*: Target Kubernetes version (default `1.36`).
* `--fail-on <SEVERITY>`: Threshold causing exit `1` (`error`, `warning`, `note`, `info`, `any`, `none`).
* `-q, --quiet`: Minimal output.

**Examples:**
```bash
yamlr check ./deploy/deployment.yaml --k8s-version 1.36
yamlr check ./k8s --fail-on warning -q
```

---

### `audit`
Run a compliance, deprecated API, and secret-exposure audit across manifests.

**Syntax:**
```bash
yamlr audit [OPTIONS] [PATH]
```

**Options:**
* `[PATH]`: Manifest file or directory (default `.`).
* `-o, --output <FORMAT>`: `text` (default), `json`, or `sarif`.

**Examples:**
```bash
yamlr audit ./manifests
yamlr audit ./manifests -o sarif > audit.sarif
```

---

### `catalog`
List built-in Kubernetes API deprecation rules and static diagnostic checks.

**Syntax:**
```bash
yamlr catalog [OPTIONS]
```

**Options:**
* `-c, --category <CATEGORY>`: Filter checks by category (e.g. `Networking`, `Security`, `Storage`, `Reliability`).
* `-j, --json`: Emit machine-readable JSON output.

**Examples:**
```bash
yamlr catalog
yamlr catalog --category Networking
yamlr catalog --json
```

---

### `explain`
Show rationale, trigger conditions, and remediation guidance for a diagnostic rule ID.

**Syntax:**
```bash
yamlr explain [RULE_ID]
```

**Examples:**
```bash
yamlr explain NET-001
yamlr explain SEC-008
```

---

### `rules`
Display built-in rule counts and locally loaded custom VAP/OPA policies from `.yamlr/policies/`.

**Syntax:**
```bash
yamlr rules
```

**Example:**
```bash
yamlr rules
```

---

### `graph`
Display cross-resource dependency edges across Services, Deployments, Ingresses, ConfigMaps, Secrets, and PVCs.

**Syntax:**
```bash
yamlr graph [OPTIONS] [PATH]
```

**Options:**
* `[PATH]`: Manifest file or directory (default `.`).
* `-f, --focus <PATTERN>`: Filter edges matching a specific kind or resource name.

**Examples:**
```bash
yamlr graph ./manifests
yamlr graph ./manifests --focus Service
```

---

### `drift`
Inspect multi-version API drift and cross-resource topology drift across a directory.

**Syntax:**
```bash
yamlr drift [PATH]
```

**Examples:**
```bash
yamlr drift ./manifests
yamlr drift ./deploy/ingress.yaml
```

---

### `metrics` (`roi`, `impact`, `pulse`, `stats`)
Report workspace manifest health telemetry, blast radius, and auto-fix readiness metrics.

**Syntax:**
```bash
yamlr metrics [OPTIONS] [PATH]
```

**Options:**
* `[PATH]`: Manifest file or directory (default `.`).
* `-o, --output <FORMAT>`: `text` (default) or `json`.
* `--json`: Shorthand for `--output json`.

**Examples:**
```bash
yamlr metrics ./manifests
yamlr stats ./manifests --json
```

---

## Healing, Formatting & Migration Commands

### `heal` (`fix`)
Repair schema violations, deprecated APIs, security issues, and cross-resource mismatches while preserving comments and layout.

* `yamlr heal` **previews by default** (non-destructive) unless `--apply` (`-a`) is supplied.
* `yamlr fix` applies in-place by default unless `--dry-run` (`-d`) is supplied (if both `--dry-run` and `--apply` are given, `--dry-run` wins).

**Syntax:**
```bash
yamlr heal [OPTIONS] [PATH]
yamlr fix [OPTIONS] [PATH]
```

**Options:**
* `[PATH]`: Manifest file or directory (default `.`).
* `-a, --apply`: Write verified repairs in-place with automatic backup/rollback support.
* `-d, --dry-run`: Preview changes without writing files (never generates stubs).
* `--diff`: Print unified diff of proposed fixes.
* `--summary`: Print remediation summary report.
* `--workspace <DIR>` *(alias `--workspace-dir`)*: Root directory for workspace-wide cross-resource resolution.
* `-k, --k8s-version <VERSION>` *(alias `--kube-version`)*: Target Kubernetes version (default `1.36`).
* `--crd <PATH>`: Custom CRD YAML directory or file.
* `-o, --output <FORMAT>`: `text`, `json`, or `sarif`.
* `-f, --output-file <PATH>`: Write healing report to file.
* `--ingest-opa <PATH>`: Ingest exported OPA constraints JSON to guide fixes.
* `--ingest-kyverno <PATH>`: Ingest Kyverno policy YAML to guide fixes.
* `--generate-stubs` *(alias `--create-stubs`)*: Create missing stub ConfigMaps/Secrets referenced by workloads (requires apply mode).
* `--helm` / `--kustomize` / `--reconcile-kustomize`: Render Helm/Kustomize inputs before processing.
* `--verify-kubectl`: Run an extra local `kubectl --dry-run=client` check when `kubectl` is installed.
* `--explain-gate`: Show details when a safety gate blocks or defers an unsafe repair.
* `--exit-zero`: Return exit code `0` even when diffs remain unapplied.
* `--otel` *(alias `--export-metrics`)* / `--push-telemetry`: Emit telemetry/metrics.

**Examples:**
```bash
# Preview proposed fixes safely without modifying files
yamlr heal ./manifests --diff

# Apply repairs in-place across a workspace
yamlr heal ./manifests --apply

# Preview repairs with Kyverno policy guidance
yamlr heal ./k8s --ingest-kyverno policies/disallow-root.yaml --dry-run
```

---

### `diff`
Preview proposed comment-preserving edits without touching files on disk.

**Syntax:**
```bash
yamlr diff [OPTIONS] [PATH]
```

**Options:**
* `[PATH]`: Manifest file or directory (default `.`).
* `-u, --unified`: Show unified diff format.

**Examples:**
```bash
yamlr diff ./manifests --unified
yamlr diff ./manifests/ingress.yaml
```

---

### `fmt`
Format manifests deterministically to canonical Kubernetes structure. Previews to stdout unless `--write` (`-w`) is specified.

**Syntax:**
```bash
yamlr fmt [OPTIONS] [PATH]
```

**Options:**
* `[PATH]`: Manifest file, directory (default `.`), or `-` for stdin.
* `-w, --write`: Overwrite formatted files on disk.

**Examples:**
```bash
# Preview formatted output to stdout
yamlr fmt ./manifests/deployment.yaml

# Format directory in-place
yamlr fmt --write ./manifests

# Read from stdin
cat deployment.yaml | yamlr fmt -
```

---

### `migrate`
Upgrade deprecated Kubernetes `apiVersion` definitions toward modern stable APIs.

**Syntax:**
```bash
yamlr migrate [OPTIONS] [PATH]
```

**Options:**
* `[PATH]`: Manifest file or directory (default `.`).
* `--to <VERSION>` *(alias `--k8s-version`)*: Target Kubernetes version (e.g. `1.36`).
* `-a, --apply`: Write upgrades in-place with backups.
* `-d, --diff`: Show colored unified diff preview.
* `--dry-run`: Preview proposed upgrades without modifying disk.
* `--no-backup`: Skip backup file creation.
* `-q, --quiet`: Suppress detailed output.

**Examples:**
```bash
yamlr migrate ./manifests --to 1.36 --diff
yamlr migrate ./manifests --to 1.36 --apply
```

---

### `secure`
Generate default workload isolation `NetworkPolicy` manifests for discovered workloads.

**Syntax:**
```bash
yamlr secure [OPTIONS] [PATH]
```

**Options:**
* `[PATH]`: Manifest file or directory (default `.`).
* `-o, --output <FILE>`: Output path for generated policies.

**Examples:**
```bash
yamlr secure ./manifests
yamlr secure ./manifests -o ./manifests/network-policies.yaml
```

---

### `rollback` (`restore`)
Inspect healing transaction history or revert files to a recorded pre-edit snapshot.

**Syntax:**
```bash
yamlr rollback [OPTIONS] [TRANSACTION_ID]
```

**Options:**
* `[TRANSACTION_ID]`: Optional specific transaction UUID (mutually exclusive with `--list`).
* `-l, --list`: List recorded healing transactions.
* `-j, --journal <PATH>`: Explicit journal file path.

**Examples:**
```bash
yamlr rollback --list
yamlr rollback
yamlr rollback 9b1deb4d-3b7d-4bad-9bdd-2b0d7b3dcb6d
```

---

## Workspace, Schema & Policy Commands

### `init`
Create `.yamlr.yaml` in `[PATH]` with detected project layout and default `k8s_version: "1.36"`.

**Syntax:**
```bash
yamlr init [OPTIONS] [PATH]
```

**Options:** `-f, --force` (overwrite existing `.yamlr.yaml`). `[PATH]` defaults to `.`.

**Examples:**
```bash
yamlr init
yamlr init ./infra --force
```

---

### `schema`
Manage cached OpenAPI specifications and custom CRD schemas offline.

**Syntax:**
```bash
yamlr schema <SUBCOMMAND>
```

**Subcommands & Examples:**
```bash
# Ingest Custom Resource Definitions into local validation cache
yamlr schema ingest ./deploy/crds

# Download/cache schemas for a newer Kubernetes version (e.g. 1.38)
yamlr schema fetch 1.38
yamlr schema fetch --offline 1.36

# List available embedded and cached schemas
yamlr schema list

# Remove cached schema files
yamlr schema clean
```

---

### `vap` (`export-vap`)
Export built-in checks as Kubernetes `ValidatingAdmissionPolicy` YAML or ingest policies into `.yamlr/policies/`.

**Syntax:**
```bash
yamlr vap [OPTIONS] [export|ingest] [PATH]
```

**Options:** `--ingest`, `-f, --file <PATH>`, `--name <NAME>` (default `yamlr-workload-integrity`), `-o, --output <FILE>`.

**Examples:**
```bash
yamlr vap export -o policy-bundle.yaml
yamlr vap ingest ./policies/disallow-latest.yaml
```

---

### `baseline`
Snapshot or verify semantic manifest baseline hashes.

**Syntax:**
```bash
yamlr baseline [OPTIONS] [PATH]
```

**Options:** `--file <FILE>` (default `.yamlr-baseline.json`), `-c, --create`, `--check` (`--create` and `--check` are mutually exclusive). `[PATH]` defaults to `.`.

**Examples:**
```bash
# Save initial approved baseline
yamlr baseline ./manifests --create --file .yamlr-baseline.json

# Verify current manifests match the approved baseline in CI
yamlr baseline ./manifests --check --file .yamlr-baseline.json
```

---

### `admin`
Perform local maintenance operations cleanly.

**Syntax:**
```bash
yamlr admin <cache-clear|journal-prune|config-reset>
```

**Examples:**
```bash
yamlr admin cache-clear
yamlr admin journal-prune
yamlr admin config-reset
```

---

## Fingerprinting, Signing & Compliance Commands

### `dna`
Compute format- and comment-invariant Semantic DNA fingerprints for Kubernetes resources.

**Syntax:**
```bash
yamlr dna [OPTIONS] [PATH]
```

**Options:** `-j, --json`, `--full` (print full untruncated SHA-256 hashes). `[PATH]` defaults to `.`.

**Examples:**
```bash
yamlr dna ./manifests
yamlr dna ./manifests --json --full
```

---

### `sign` and `verify`
Generate or verify HMAC manifest integrity annotations. The signing key can be passed via `--key` or environment variable.

**Syntax:**
```bash
yamlr sign [OPTIONS] [PATH]
yamlr verify [OPTIONS] [PATH]
```

**Options:** `-k, --key <KEY>`, `-w, --write` (`sign` only; writes annotations in-place). `[PATH]` defaults to `.`.

**Examples:**
```bash
yamlr sign ./manifests --write --key "$YAMLR_SIGNING_KEY"
yamlr verify ./manifests --key "$YAMLR_SIGNING_KEY"
```

---

### `evidence`
Export local compliance and remediation evidence archives or JSON reports.

**Syntax:**
```bash
yamlr evidence [OPTIONS] [PATH]
```

**Options:** `-o, --output <FILE>` (default `yamlr-evidence.tar.gz`), `-j, --json`. `[PATH]` defaults to `.`.

**Examples:**
```bash
yamlr evidence ./manifests -o release-evidence.tar.gz
yamlr evidence ./manifests --json
```

---

### `idp-export`
Export discovered Kubernetes resource topology for developer portals and monitoring systems.

**Syntax:**
```bash
yamlr idp-export [OPTIONS] [PATH]
```

**Options:** `-o, --output <FILE>`, `-f, --format <FORMAT>` (`backstage` [default], `port`, `prometheus`, `metrics`, `otel`). `[PATH]` defaults to `.`.

**Examples:**
```bash
yamlr idp-export ./manifests --format backstage -o catalog-info.yaml
yamlr idp-export ./manifests --format prometheus
```

---

## Fleet, Editor & Admission Integration Commands

### `fleet` *(Enterprise)*
Audit or remediate manifests across multiple repositories.

**Syntax:**
```bash
yamlr fleet [OPTIONS] [PATH]
```

**Options:** `-k, --k8s-version <VERSION>` (default `1.36`), `--branch <BRANCH>`, `-a, --apply`, `-j, --json`, `--create-pr`, `--dry-run-git`. `[PATH]` defaults to `.`.

**Examples:**
```bash
yamlr fleet ./repos --k8s-version 1.36 --json
yamlr fleet ./repos --apply --create-pr
```

---

### `watch`
Monitor manifest files in a directory and re-scan automatically when saved.

**Syntax:**
```bash
yamlr watch [PATH]
```

**Example:**
```bash
yamlr watch ./manifests
```

---

### `mcp` and `lsp`
Start local `stdio` servers for AI coding agents (`mcp`) or editors (`lsp`).

**Syntax:**
```bash
yamlr mcp [--install-config | --config]
yamlr lsp
```

**Examples:**
```bash
yamlr mcp --install-config
yamlr mcp
yamlr lsp
```

---

### `webhook`
Run the local mutating admission HTTP listener (`admission.k8s.io/v1` `AdmissionReview` `POST`, max 2 MiB body). Terminate TLS upstream with a reverse proxy or sidecar.

**Syntax:**
```bash
yamlr webhook [OPTIONS]
```

**Options:** `--port <PORT>` (default `8443`), `--dry-run`. (Supplying `--tls-cert` or `--tls-key` is explicitly rejected because the listener speaks HTTP only.)

**Examples:**
```bash
yamlr webhook --port 8443
yamlr webhook --port 8443 --dry-run
```

---

### `rpc` (`service`, `daemon`)
Reserved loopback service interface (`-p/--port <PORT>`, `--dry-run`/`--test`, `--serve`/`--listen`). Network listener binding is currently not implemented and exits non-zero; use `yamlr mcp`, `yamlr lsp`, or `yamlr webhook`.

**Syntax:**
```bash
yamlr rpc [OPTIONS]
```

**Example:**
```bash
yamlr rpc --help
```

---

## Setup, Licensing & Reference Commands

| Command | Syntax | Example | Purpose |
|:--|:--|:--|:--|
| `install` | `yamlr install [--git-hook]` | `yamlr install --git-hook` | Show setup instructions or install local Git hook |
| `completion` | `yamlr completion <SHELL>` | `yamlr completion bash` | Print shell completions (`bash`, `zsh`, `fish`, `powershell`, `pwsh`) |
| `auth` | `yamlr auth <status\|activate>` | `yamlr auth activate <TOKEN>` | Inspect or activate offline RS256 license key |
| `subscribe` | `yamlr subscribe [-k <KEY>]` | `yamlr subscribe --key <TOKEN>` | Inspect subscription or activate key |
| `upgrade` | `yamlr upgrade` | `yamlr upgrade` | Show binary upgrade steps |
| `doctor` (`diagnose`) | `yamlr doctor [-v]` | `yamlr doctor --verbose` | Check CLI health and embedded schemas |
| `guide` | `yamlr guide [TOPIC]` | `yamlr guide selectors` | View conceptual terminal guide |
| `manual` (`man`) | `yamlr manual` | `yamlr manual` | Show built-in terminal manual |
| `demo` | `yamlr demo` | `yamlr demo` | Run sample manifest walkthrough |
| `features` | `yamlr features` | `yamlr features` | List built-in healing stages |
| `status` | `yamlr status` | `yamlr status` | Inspect current workspace status |
| `legal` | `yamlr legal` | `yamlr legal` | Print license terms & notices |
| `welcome` | `yamlr welcome` | `yamlr welcome` | Print quickstart onboarding summary |
| `version` | `yamlr version [--json]` | `yamlr version --json` | Print CLI version and architecture |
| `help` | `yamlr help` | `yamlr scan --help` | Print top-level or command help |
