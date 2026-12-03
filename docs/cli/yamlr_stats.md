# yamlr stats

**Workspace Health, Topology & Remediation Telemetry**

Reports live workspace telemetry derived directly from Kubernetes OpenAPI schema validation, API deprecation detection, integrity/reference audits, topology edges, and dry-run auto-repair readiness (`stats` is an alias for `yamlr metrics`, `pulse`, `roi`, and `impact`).

## Usage
```bash
yamlr stats [TARGET] [--json] [-o text|json]
```

## Flags
* `-h, --help`: Show this help message.
* `--json` / `-o json`: Output structured JSON telemetry (`target_path`, `k8s_version`, `files_analyzed`, `total_resources`, `workloads`, `configurations`, `networking`, `cross_resource_dependencies`, `avg_blast_radius_risk`, `schema_violations`, `integrity_violations`, `deprecated_apis`, `policy_violations`, `auto_fixable_findings`, `health_score`).

## Metrics Displayed
* **Resource Footprint**: Total discovered Kubernetes resources split into Workloads, Configurations, and Networking resources.
* **Cross-Resource Edges & Blast Radius**: Relational dependency edge count and average blast radius score.
* **Real Audit & Repair Telemetry**: Schema/syntax violations, integrity/reference issues, deprecated APIs, workspace policy violations, auto-fixable findings count, and overall `0–100` workspace health score.

## Examples
```bash
# View workspace health and remediation telemetry
yamlr stats ./k8s

# Export structured JSON telemetry for CI/M&A audits
yamlr stats ./k8s --json
```

---
*Note: Telemetry is computed locally from manifest ASTs and topology graphs with zero external egress.*
