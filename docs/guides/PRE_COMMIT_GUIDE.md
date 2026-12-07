# Pre-Commit Hook Integration Guide

Catch invalid schemas, broken selectors, deprecated APIs, and unformatted YAML on every local Git commit before code leaves your workstation.

---

## Quick Setup (`.pre-commit-config.yaml`)

Add Yamlr to your repository's `.pre-commit-config.yaml`:

```yaml
repos:
  - repo: https://github.com/yamlr/yamlr
    rev: v0.1.7
    hooks:
      # Safe read-only preview (blocks commit and displays fixes needed)
      - id: yamlr-heal

      # Or auto-repair manifests in-place before commit:
      # - id: yamlr-heal-apply

      # Canonical Kubernetes formatting:
      # - id: yamlr-fmt
      #   args: ["-w"]

      # Block commit on CRITICAL/ERROR violations:
      - id: yamlr-scan
        args: ["--fail-on", "error"]
```

Install the Git hooks locally:

```bash
pre-commit install
```

---

## Built-In Zero-Dependency Git Hook

Prefer not to install the Python `pre-commit` runner? Install Yamlr's standalone Git hook directly:

```bash
yamlr install --git-hook
```

---

## Safety Guarantees

* **Non-Destructive Preview Option:** `yamlr-heal` and `yamlr-diff` inspect staged files without modifying them unless `yamlr-heal-apply` or `--apply` is selected.
* **Schema-Verified Edits:** Any edit that fails target Kubernetes OpenAPI validation is aborted before touching the file on disk.
* **Offline Execution:** Hooks run entirely locally with no network calls or cluster credentials.
