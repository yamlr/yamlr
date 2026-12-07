# Core Concepts

Yamlr validates and repairs Kubernetes manifests locally across syntax, OpenAPI schema structure, and cross-resource relationships.

---

## 1. Cross-Resource Validation vs. Single-File Linting

Standard tools (`kubectl --dry-run=client`, single-file YAML linters) validate each document in isolation. Many production outages pass single-file validation cleanly because the defect exists **between** two files:

* **Service → Workload:** `Service.spec.selector` fails to match `Deployment.spec.template.metadata.labels`, or `targetPort` does not match any container port.
* **Ingress → Service:** Backend `service.name` or `service.port` points to a missing Service or unexposed port.
* **Workload → ConfigMap / Secret / PVC:** Containers mount volumes or reference keys (`configMapKeyRef`, `secretKeyRef`, `claimName`) that are missing or misspelled.
* **Autoscaling & Availability:** HorizontalPodAutoscalers target missing workloads or conflict with static replica counts, and PodDisruptionBudgets block node drains.
* **Scheduling & RBAC:** Workloads reference deprecated node selector labels, legacy ServiceAccount keys, or retired `apiVersion` groups.

Yamlr indexes all manifests in your target file, directory, Helm template render, or Kustomize overlay together so cross-resource issues are caught and fixed as a coherent unit.

---

## 2. Comment & Formatting Preservation

Traditional YAML tools parse files into plain dictionaries and re-serialize them, stripping inline comments (`# NOTE:`), blank lines, key ordering, and custom string block styles.

Yamlr preserves existing comments, vertical whitespace, key layout, and template expressions (`{{ ... }}`) around modified fields so diffs stay minimal and easy to review in pull requests.

---

## 3. Non-Destructive Safety Guarantees

Yamlr follows a strict safety workflow before any file on disk changes:

1. **Preview by Default:** Running `yamlr heal`, `yamlr diff`, or `yamlr migrate` previews edits without writing to disk unless `--apply` is explicitly supplied (`yamlr fix` applies in-place unless `--dry-run` is passed).
2. **Pre-Write Schema Verification:** Proposed repairs are checked against the target Kubernetes OpenAPI schema (`v1.21`–`v1.37`, default `1.36`). Invalid repairs are aborted before touching your file.
3. **Atomic Backups & Rollback:** Applied changes record recovery snapshots so `yamlr rollback` can revert a healing transaction cleanly.
4. **Local-Only Execution:** All scans, diffs, and repairs run offline in process memory with zero cluster credentials required.

---

## 4. Severity Levels & CI Quality Gates (`--fail-on`)

When running `yamlr scan` or `yamlr check` in CI, use `--fail-on` to decide which issue severity should fail the build (return exit code `1`):

| Flag Value (`--fail-on`) | Build Fails (Exit Code `1`) When Found | When to Use |
|:--|:--|:--|
| `error` *(default)* | Serious issues: `CRITICAL` bugs, `ERROR` violations, or removed Kubernetes APIs (for example broken Service ports or removed `extensions/v1beta1`) | Standard CI gate to block broken manifests before deploy |
| `warning` | Everything in `error`, plus warnings (for example upcoming API deprecations or missing resource limits) | Strict pre-release or cluster upgrade readiness checks |
| `note` / `info` / `any` | Any diagnostic finding at all, including informational hygiene hints | Enforcing strict repo-wide cleanliness |
| `none` | Never fails on lint/policy diagnostics (still fails on unreadable files, bad flags, or invalid YAML syntax) | Informational or dashboard-only reporting runs |

### Quick Examples

```bash
# Default behavior: fail only on critical/error issues and removed APIs
yamlr scan ./manifests --fail-on error

# Fail on warnings too (recommended before Kubernetes upgrades)
yamlr scan ./manifests --fail-on warning

# Report findings without failing the CI job
yamlr scan ./manifests --fail-on none
```
