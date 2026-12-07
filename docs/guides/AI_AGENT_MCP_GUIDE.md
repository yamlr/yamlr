# Yamlr Model Context Protocol (MCP) Integration Guide

Give AI coding assistants (Cursor, Claude Desktop, Windsurf, Antigravity) an offline deterministic Kubernetes validator and auto-remediator over `stdio` JSON-RPC so generated manifests conform to your target cluster version without losing existing comments.

---

## 1. Install & Verify Yamlr

Install via PyPI, Homebrew, or standalone binary (`pip install yamlr` / `brew install yamlr/tap/yamlr`), then verify:

```bash
yamlr --version
```

Generate or print your exact MCP client config path with:

```bash
yamlr mcp --install-config
yamlr mcp --config
```

---

## 2. Client Configuration

Add the `yamlr` stdio server to `.cursor/mcp.json`, Claude Desktop (`claude_desktop_config.json`), Windsurf, or your IDE MCP settings:

```json
{
  "mcpServers": {
    "yamlr": {
      "command": "yamlr",
      "args": ["mcp"]
    }
  }
}
```

---

## 3. Tools Exposed to AI Agents

| Tool | Purpose | Key Arguments | Output |
|:--|:--|:--|:--|
| `yamlr_scan` | Local OpenAPI schema validation and cross-resource audit. | `manifest` (string, required)<br/>`k8s_version` (string, default `"1.36"`) | JSON status and violation diagnostics. |
| `yamlr_heal` | Deterministic comment-preserving manifest repair. | `manifest` (string, required)<br/>`k8s_version` (optional) | JSON containing `healed_manifest` and `changed`. |

---

## 4. Recommended Agent Guardrail Rule

Add this instruction to `.cursorrules` or your coding assistant project instructions:

```markdown
# Kubernetes Manifest Safety Rule
When generating or modifying Kubernetes YAML:
1. Run `yamlr_heal` on the YAML first so schema fields and deprecated APIs are fixed cleanly without dropping comments.
2. Run `yamlr_scan` against the project's target Kubernetes version (`1.36` by default) to confirm zero blocking errors remain.
3. Only present or save manifests that pass Yamlr verification.
```

---

## 5. Local Security Guarantees

* **100% Air-Gapped:** `yamlr mcp` processes manifests locally in memory over `stdio` with zero outbound network calls.
* **Zero Cluster Credentials Required:** Validates offline without `kubeconfig` access.
