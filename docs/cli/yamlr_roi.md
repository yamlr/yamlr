# yamlr roi

**Workspace Health, Blast Radius & Remediation Telemetry**

Displays factual workspace telemetry computed directly from Kubernetes manifest ASTs, schema validation, API deprecations, and cross-resource topology (`roi` / `impact` are aliases for `yamlr metrics`, `stats`, and `pulse`).

## Usage
```bash
yamlr roi [PATH] [--json] [-o text|json]
yamlr impact [PATH] [--json] [-o text|json]
```

## Flags
* `-h, --help`: Show this help message.
* `--json` / `-o json`: Output structured JSON telemetry report.

## Metrics Displayed
* **Files Analyzed & Total Resources**: Valid Kubernetes manifests and workloads, configs, and networking resources discovered.
* **Cross-Resource Edges & Avg Blast Radius**: Topology edges across Services, Deployments, ConfigMaps, Secrets, Ingresses, and PVCs.
* **Audit & Repair Readiness**: Real schema/syntax, integrity/reference, deprecated API, policy violation counts, auto-fixable finding count, and workspace `health_score` (`0–100`).

## Examples
```bash
yamlr roi ./k8s
yamlr roi ./k8s --json
```

---
*Note: Telemetry is computed offline with zero external data egress.*
