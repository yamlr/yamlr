# 🏛️ Yamlr Engine Definitive Architectural Mental Model & Connective Tissue

**Version:** v0.1.6+ (Dev / v0.1.6 Hardening Series)  
**Core Mission:** Safe, zero-assumption, comment-preserving cross-resource auto-repair for Kubernetes manifests.

---

## 🗺️ System Architecture & Data Flow

```
Raw Manifests (.yaml / .yml / Stdin / Helm / Kustomize)
                          │
                          ▼
            ┌───────────────────────────┐
            │   Universal Ingestion     │
            │  (UTF-8 BOM, CRLF norm)   │
            └─────────────┬─────────────┘
                          │
                          ▼
            ┌───────────────────────────┐
            │   Template Masking Gate   │
            │  (template_masker.rs)     │
            │ Mask {{...}} & Helm lines │
            └─────────────┬─────────────┘
                          │
                          ▼
            ┌───────────────────────────┐
            │   CST Sharder & Struct    │
            │ (sharder.rs, structurer)  │
            └─────────────┬─────────────┘
                          │
                          ├─────────────────────────────────────────────────┐
                          ▼                                                 ▼
            ┌───────────────────────────┐                     ┌───────────────────────────┐
            │ Single-Doc Fast Path      │                     │ Multi-Doc Workspace Graph │
            │ (Syntactic & Schema)      │                     │ (Cross-Resource Topology) │
            └─────────────┬─────────────┘                     └─────────────┬─────────────┘
                          │                                                 │
                          └───────────────────────┬─────────────────────────┘
                                                  │
                                                  ▼
                                    ┌───────────────────────────┐
                                    │   Native Healer Pipeline  │
                                    │   (healing.rs, healers/)  │
                                    └─────────────┬─────────────┘
                                                  │
                                                  ▼
                                    ┌───────────────────────────┐
                                    │ Surgical Diff & Grafter   │
                                    │ (reconstructor +          │
                                    │  surgical_patch.rs)       │
                                    └─────────────┬─────────────┘
                                                  │
                                                  ▼
                                    ┌───────────────────────────┐
                                    │  Pre-Write Schema Gate    │
                                    │  (V1 \ V0 Delta Rule)     │
                                    └─────────────┬─────────────┘
                                                  │
                                                  ▼
                                    ┌───────────────────────────┐
                                    │ Token Unmasking & Output  │
                                    │ (CLI Diff / Atomic Write) │
                                    └───────────────────────────┘
```

---

## 🧬 Connective Tissue Mapping (Inter-File Ripple Matrix)

| Source Module | Direct Dependent | Connective Tissue Description | Ripple Effect of Changes |
| :--- | :--- | :--- | :--- |
| `native_core/src/healers/template_masker.rs` | `cli/heal_cmd.rs`, `cli/scan_manifest.rs` | Replaces Go/Helm expressions (`{{ ... }}`) and standalone control lines (`{{- if ...}}`) with whitespace-preserving placeholders. | A failure to preserve exact indentation in control lines corrupts block scalars (`- \|`) downstream in the AST parser. |
| `native_core/src/healers/ref_alignment.rs` | `configmap_healer.rs`, `secret_healer.rs`, `pvc_healer.rs`, `service_account_healer.rs`, `referential_healer.rs` | Shared Kustomize hashed-suffix matching (`-xxxxxxxxxx`), fuzzy `similarity_ratio` selection, and AST node/shard replacement. | Centralizes similarity alignment and shard synchronization so all reference healers respect identical matching invariants. |
| `native_core/src/healers/typo_dictionaries.rs` | `healers/typo_healer.rs` | Static hash sets of valid Kubernetes schema keys (`SERVICE_SPEC_KEYS`, `CONTAINER_SPEC_KEYS`, `OPENSHIFT_TEMPLATE_ROOT_KEYS`). | Adding keys preserves custom/GA fields from false-positive Levenshtein key coercions. |
| `native_core/src/cli/surgical_patch.rs` | `cli/heal_document.rs` | Reverts cosmetic-only diff hunks (blank lines, inline comment spacing, flow maps, CRLF) back to original bytes when `serde_yaml::Value` semantics match identically. | Guarantees minimal single-line PR diffs without dropping semantic fixes or `yamlr` advisory markers. |
| `native_core/src/cli/config_loader.rs` | `scan_args.rs`, `scan_cmd.rs`, `scan_crd.rs`, `doctor_cmd.rs` | Loads `.yamlr.yaml` workspace overrides (`k8s_version`, `fail_on`, `schema_gate`, `schemas.custom_crds_dir`). | Explicit CLI flags always win; `.yamlr.yaml` supplies repo defaults when CLI flags are omitted. |
| `native_core/src/cli/policy_loader.rs` | `cli/vap_cmd.rs`, `cli/scan_manifest.rs`, `cli/utility_cmds.rs` | Persists ingested `ValidatingAdmissionPolicy` CEL bundles to `.yamlr/policies/*.vap.json` and loads workspace `*.rego` rules for `yamlr scan` and `yamlr rules`. | Enables offline admission-policy enforcement directly inside `scan` using CEL quantifiers and Rego suffix/contains checks. |
| `native_core/src/cli/schema_gate.rs` | `cli/heal_writer.rs` | Deserializes healed YAML documents against embedded OpenAPI v3 schemas. | Implements $V_1 \setminus V_0$: pre-existing baseline issues ($V_0$) are allowed while newly introduced regressions ($V_1 \setminus V_0$) abort writes fail-closed. |
| `native_core/src/cluster/tls_config.rs` | `cli/webhook_cmd.rs` | Provides `WebPkiClientVerifier` optional mTLS client CA verification (`--client-ca` / `YAMLR_WEBHOOK_CLIENT_CA`) and `WebhookRateLimiter`. | Enforces bounded worker concurrency (`64`) and token-bucket throttling on live admission requests. |
| `native_core/src/security/attestation.rs` | `cli/evidence_cmd.rs`, `lib_wrappers.rs` | Produces offline canonical SHA-256 In-Toto SLSA v0.2 digest provenance bundles and checks static `@sha256:...` digest pinning. | Operates 100% air-gapped without claiming remote OCI Fulcio/Rekor network signing. |
| `native_core/src/cli/metrics_cmd.rs` | `cli/dispatch.rs`, `cli/utility_cmds.rs` (`stats`, `roi`, `pulse`, `metrics`) | Computes live workspace telemetry (discovered resources, cross-resource topology edges, schema/integrity/deprecation/policy findings, auto-fixable count, health score). | Replaces static estimates with real engine scan and remediation counts. |

---

## 🛡️ The 4 Trust Pillars & Invariant Guarantees

1. **Zero-Assumption Principle:** Yamlr never guesses author intent. If multiple interpretations exist (e.g., ambiguous indentation or port assignments), Yamlr emits an advisory (`S0`) and refuses mutation (`fail-closed`).
2. **Comment & Formatting Preservation:** Yamlr mutates byte slices in-place without round-tripping through lossy YAML serialization dictionaries. Author comments, blank lines, and flow-style elements remain intact.
3. **Idempotency Double-Pass:** Every healed output $H(x)$ is passed through the healing engine a second time: $H(H(x)) = H(x)$. If second pass produces non-zero delta, write aborts immediately.
4. **Pre-Write OpenAPI Invariant Verification:** No file is written to disk unless it passes RFC 1123 naming, YAML syntax, and OpenAPI v3 Kubernetes structural validation.
