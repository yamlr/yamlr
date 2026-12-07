# Getting Started with Yamlr

Yamlr audits, formats, and repairs Kubernetes YAML manifests locally before they reach your cluster or GitOps pipeline. Unlike linters that only report warnings, Yamlr preserves comments and formatting while fixing schema errors, deprecated APIs, and cross-resource mismatches.

---

## Table of Contents

1. [Installation](#1-installation)
2. [Initialize Your Workspace (`yamlr init`)](#2-initialize-your-workspace-yamlr-init)
3. [Your First Manifest Audit (`yamlr scan`)](#3-your-first-manifest-audit-yamlr-scan)
4. [Previewing Auto-Repairs Safely (`yamlr diff` / `yamlr heal`)](#4-previewing-auto-repairs-safely-yamlr-diff--yamlr-heal)
5. [Applying Repairs & Atomic Rollback](#5-applying-repairs--atomic-rollback)
6. [Using the Python SDK](#6-using-the-python-sdk)

---

## 1. Installation

Choose any installation channel below. All distributions run offline against embedded Kubernetes schemas.

### PyPI (macOS, Linux & Windows)
```bash
pip install yamlr
```

### Homebrew (macOS & Linux)
```bash
brew install yamlr/tap/yamlr
```

### Direct Install Script (macOS & Linux)
```bash
curl -fsSL https://get.yamlr.dev/install.sh | sh
```

### Direct Install Script (Windows PowerShell)
```powershell
irm https://get.yamlr.dev/install.ps1 | iex
```

### Docker / OCI Container
```bash
docker run --rm -v "$(pwd):/work" ghcr.io/yamlr/yamlr:v0.1.7 scan /work
```

### VS Code Extension
Install the `yamlr.yamlr-k8s` extension from the Visual Studio Marketplace:
```bash
code --install-extension yamlr.yamlr-k8s
```

### Verify Your Environment
```bash
yamlr --version
yamlr doctor
```

---

## 2. Initialize Your Workspace (`yamlr init`)

Run `yamlr init` in your manifest repository root:

```bash
yamlr init
```

This creates a `.yamlr.yaml` configuration file tuned for your workspace (for example, Flat Kubernetes Manifests, Helm charts, or Kustomize overlays) with a default target version of **`1.36`**.

To overwrite an existing `.yamlr.yaml`:
```bash
yamlr init --force
```

---

## 3. Your First Manifest Audit (`yamlr scan`)

Run a read-only audit on your manifests directory:

```bash
yamlr scan ./manifests
```

### What `yamlr scan` Checks
* **No Files Modified:** `scan` is strictly read-only.
* **Offline Kubernetes OpenAPI Validation:** Validates resources against embedded OpenAPI schemas (**default `1.36`**, supporting **`v1.21` through `v1.37`** completely offline, with `yamlr schema fetch <VERSION>` for newer upstream releases).
* **Cross-Resource Integrity:** Verifies links across Services, Deployments, Ingresses, ConfigMaps, Secrets, ServiceAccounts, HPAs, PDBs, and PVCs.
* **API Deprecations & Security Hygiene:** Checks for retired Kubernetes `apiVersion` strings and pod/workload hardening issues.

Override the target Kubernetes version at runtime when testing an upcoming cluster upgrade:
```bash
yamlr scan ./manifests --k8s-version 1.37
```

Export machine-readable SARIF 2.1.0 or JSON reports:
```bash
yamlr scan ./manifests --sarif -f yamlr.sarif
yamlr scan ./manifests --json
```

---

## 4. Previewing Auto-Repairs Safely (`yamlr diff` / `yamlr heal`)

Yamlr uses a non-destructive **preview-by-default** workflow:

```bash
# Show unified diff of proposed changes without modifying files
yamlr diff ./manifests

# Or inspect proposed heal changes with exit code 1 when fixes exist
yamlr heal ./manifests --diff

# Preview remediation summary without full diff lines
yamlr heal ./manifests --dry-run --summary
```

---

## 5. Applying Repairs & Atomic Rollback

Once you approve the previewed diff, apply repairs cleanly while keeping comments and layout intact:

```bash
yamlr heal ./manifests --apply
```

Every `yamlr heal --apply` run records pre-edit snapshots locally so you can restore files immediately if needed:

```bash
# List recent healing transactions
yamlr rollback --list

# Revert the latest transaction (or pass a specific <transaction> ID)
yamlr rollback
```

To normalize key ordering cleanly to canonical Kubernetes style without full remediation:
```bash
yamlr fmt ./manifests         # Preview to stdout
yamlr fmt --write ./manifests # Write formatted files in-place
```

---

## 6. Using the Python SDK

After `pip install yamlr`, you can call the native Rust engine directly from Python scripts and CI tools:

```python
import yamlr

manifest = """
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web # production API
spec:
  template:
    spec:
      containers:
        - name: app
          ports:
            - containerPort: 8080
              protocol: tcp
"""

healed, warnings = yamlr.heal_manifest(manifest, target_version="1.36")
violations = yamlr.scan_manifest(healed, target_version="1.36")
print(healed)
```

---

**Next Steps:**
* [Configuration Guide (.yamlr.yaml)](/docs/configuration)
* [Complete CLI Reference](/docs/cli-reference)
* [CI/CD Integration & GitHub Actions](/docs/ci-cd-integration)
