# yamlr — Kubernetes Manifest Safety & Healing Engine

**Kubernetes validates syntax. Yamlr ensures cross-resource integrity and safe, comment-preserving auto-repair.**

`kubectl apply` checks individual resource schemas in isolation. Yamlr validates configurations across your workloads, Services, Ingresses, ConfigMaps, Secrets, and policies offline before changes reach a cluster.

---

## Key Capabilities

* **Cross-Resource Integrity** — Catches Service-to-Workload selector mismatches, port misalignments, orphaned Ingress backends, and missing key references.
* **Comment-Preserving Auto-Repair (`yamlr heal`)** — Repairs deprecated APIs, missing security controls, and schema violations without dropping inline comments or formatting.
* **Air-Gapped & Local-First** — Validates completely offline against embedded Kubernetes OpenAPI specifications (`v1.21`–`v1.37`, default `1.36`). Zero data egress, zero cluster credentials required.
* **SARIF 2.1.0 & CI/CD Ready** — Emits OASIS SARIF v2.1.0 reports for GitHub Code Scanning, GitLab CI, and pre-commit hooks.

---

## Quickstart

```bash
# Scan manifests offline against Kubernetes 1.36 schema (default)
yamlr scan ./k8s

# Preview safe auto-repairs with unified diff
yamlr heal ./k8s --diff

# Apply repairs in-place with atomic rollback journal
yamlr heal ./k8s --apply
```

---

## Common Commands

```bash
yamlr scan ./k8s      # Audit manifests for syntax, schema, and semantic issues
yamlr heal ./k8s      # Preview or apply comment-preserving repairs
yamlr diff ./k8s      # Show unified diff without changing files
yamlr fmt -w ./k8s    # Normalize formatting in-place
yamlr graph ./k8s     # Render cross-resource dependency graph
yamlr drift ./k8s     # Detect multi-version API drift
yamlr doctor          # Verify local installation and embedded schemas
```

---

## Standards & Exit Codes

* **Open Standards:** OASIS SARIF 2.1.0 and Kubernetes OpenAPI v3 specifications (`v1.21`–`v1.37`).
* **Deterministic Exit Codes:** `0` Clean, `1` Violations/Diff, `2` Syntax error, `3` Usage/Config error, `4` System/I/O error.

---

**yamlr** — Kubernetes manifest safety & healing engine.  
Documentation: https://yamlr.dev | Copyright (c) 2026 Yamlr Inc. All Rights Reserved.
