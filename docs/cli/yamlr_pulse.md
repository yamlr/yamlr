# yamlr pulse

**Workspace Health Telemetry & Topology Summary**

Displays live workspace telemetry, cross-resource topology risk, and auto-remediation readiness (`pulse` is an alias for `yamlr metrics`, `stats`, `roi`, and `impact`).

## Usage
```bash
yamlr pulse [TARGET] [--json] [-o text|json]
```

## Description
Evaluates target manifests offline against embedded OpenAPI schemas, deprecation catalogs, `.yamlr/policies/` custom rules, and cross-resource topology graphs without fabricated financial estimates:
- **Topology Risk**: Cross-resource dependency edges and average blast-radius percentage.
- **Real Finding Breakdown**: Schema/syntax, integrity/reference, deprecated API, and workspace policy violation counts.
- **Remediation Readiness**: Exact count of findings auto-repairable by `yamlr heal` plus overall workspace health score (`0–100`).

## Flags
* `-o, --output <text|json>` / `--json`: Select text summary or JSON telemetry output.
* `-h, --help`: Show help message.
