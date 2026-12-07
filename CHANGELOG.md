# Yamlr Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.7] - 2026-12-06

### Added & Fixed
- **Preview vs. Apply Semantics & Windows ANSI Terminal Support (`heal_writer.rs`, `heal_cmd.rs`, `heal_reporting.rs`, `diff_viewer.rs`, `migrate_cmd.rs`)**:
  - Updated dry-run / `--diff` preview output to emit `[PREVIEW] ... (no files modified)`, `+ Proposed fix [...]` with imperative action verbs, and `Manifests With Proposed Fixes: <N> (preview only; no files modified)` while keeping `--apply` output as `[HEAL]`, `+ Remediation [...]`, and `[APPLIED]`.
  - Enabled Win32 Virtual Terminal processing (`ENABLE_VIRTUAL_TERMINAL_PROCESSING`) at startup and gated ANSI inline word-diffs cleanly behind terminal detection (`NO_COLOR`, `TERM=dumb`, `FORCE_COLOR`).
  - Wired per-violation line reporting into default text `yamlr scan` output and aligned `migrate_cmd.rs` default Kubernetes fallback to `v1.36`.
- **Kubernetes v1.36 Deprecation & Security Detectors (`volume_contract_healer.rs`, `service_network_contract_healer.rs`, `scan_manifest.rs`, `audit_engine.rs`)**:
  - Added non-mutating `SEC-024` (`gitRepo` volume removal / CVE risk) and `NET-022` (`Service.spec.externalIPs` CVE-2020-8554 risk) detectors across `scan`, `audit`, `heal` advisories, and `forensic_catalog.json` (`61` catalog entries / `56` unique rule IDs).
- **Real-Cluster Verification Suite (`samples/real-cluster-demos/`)**:
  - Added 10 commented manifest scenarios verified end-to-end against live Kubernetes (`kind` v1.34.3) covering schema types, removed APIs, silent Service selector/port blackholes, Pod Security Admission (`restricted`), fatal millibytes units, `SEC-024`/`NET-022`, and multi-repo GitOps workflows.

## [0.1.6] - 2026-12-03

### Added & Hardened
- **Workspace Config & Policy Persistence (`config_loader.rs`, `policy_loader.rs`, `vap_cmd.rs`, `scan_manifest.rs`, `utility_cmds.rs`)**:
  - Persists ingested `ValidatingAdmissionPolicy` CEL rules to `.yamlr/policies/*.vap.json` and evaluates workspace `.vap.json` and `.rego` rules during `yamlr scan`.
  - Extended embedded CEL evaluator with `.all()`, `.exists()`, `.startsWith()`, `.endsWith()`, `.contains()` and fixed exported CEL rules to cover both bare `Pod` (`object.spec.containers`) and workload templates (`object.spec.template.spec.containers`).
  - Added strict suffix matching (`endswith`) to the Rego compiler.
  - Wired `.yamlr.yaml` workspace defaults (`k8s_version`, `fail_on`, `schema_gate`, `schemas.custom_crds_dir`) uniformly across `scan`, `check`, `metrics`, and `heal`.
  - Wired live `utility_cmds::execute_rules` registry inspection, OpenAPI schema property lookup in `lsp_handlers::handle_hover`, and dynamic findings summary in `yamlr demo`.
- **Blue/Red/Black Team Security Hardening (`rollback.rs`, `grpc/server.rs`, `webhook_cmd.rs`, `heal_writer.rs`, `cache/mod.rs`, `signature.rs`, `oci.rs`)**:
  - Confined heal/scan/rollback file resolution against escaping symlinks, skipped symlink entries in recursive `WalkDir` traversals and OCI chart tar unpacking, and enforced regular-file journal checks in `rollback.rs`.
  - Hardened loopback RPC HTTP/1.1 parser against request smuggling (`Transfer-Encoding`, duplicate `Content-Length`), DNS rebinding (non-loopback `Host` `403`), route prefix bypasses, JSON error escaping, and RAII connection slot release across both `rpc` and `webhook` servers.
  - Hardened POSIX/Windows git `pre-commit` hooks and `fleet` git ref validation (`--` argument delimiters and ref-name checks).
  - Switched `ScanCache` & multi-document `signature.rs` HMAC verification to constant-time `mac.verify_slice`, normalized multi-document streams for HMAC signing, folded `.yamlr.yaml` & `.yamlr/policies/*` hashes into scan cache keys, enforced `0o600` cache permissions on Unix, added `exceeds_yaml_alias_limit` YAML bomb guard, and rejected SSRF `@`/`?`/`#` characters in `gateway_url()`.
- **Telemetry, Admission & Minimal Diff Hygiene (`metrics_cmd.rs`, `attestation.rs`, `tls_config.rs`, `ref_alignment.rs`, `surgical_patch.rs`)**:
  - Replaced synthetic hour/dollar estimates in `yamlr metrics` (`stats`, `pulse`, `roi`) with real schema/syntax, integrity/reference, deprecation, policy violation, topology edge, and auto-fixable counts.
  - Scoped `security/attestation.rs` accurately to offline canonical SHA-256 In-Toto SLSA v0.2 provenance and static `@sha256:...` digest pinning.
  - Implemented `WebPkiClientVerifier` mTLS client CA verification (`--client-ca` / `YAMLR_WEBHOOK_CLIENT_CA`), bounded concurrency (`64` connections -> HTTP 503), and `WebhookRateLimiter` (HTTP 429) in the admission webhook server.
  - Extracted shared `healers/ref_alignment.rs` helper across ConfigMap, Secret, PVC, ServiceAccount, and referential link healers.
  - Added `cli/surgical_patch.rs` semantic equivalence pass inside `heal_document.rs` and exposed exact schema/integrity violation `line_number` and `[RULE-ID]` codes in `grpc/service.rs`.
- **Legacy Cleanup (`yamlr upgrade` / `yamlr migrate`)**:
  - Separated `yamlr upgrade` (CLI release upgrade instructions) from `yamlr migrate` (Kubernetes API modernization), removed `legacy/python_v1/` and `catalog/` from `tests/` dependencies, and kept all Rust modules strictly `< 500` LOC.

## [0.1.5] - 2026-12-01

### Added & Hardened
- **Cohorts 11–20 Principal SRE Engine Hardening (P0–P2)**:
  - **Complete Kubernetes Kind Registry (`kind_healer.rs`)**: Populated core/standard Kinds (`Node`, `Endpoints`, `EndpointSlice`, `IngressClass`, `StorageClass`, `CSIDriver`, `CSINode`, `CertificateSigningRequest`, etc.) and added `is_opaque_crd_subtree`.
  - **Sharder Flow-Array Quote Fix (`sharder_keys.rs`)**: Prevented colon-splitting across quoted flow sequence strings (`["--host", "http://..."]`).
  - **Container `- env:` Sibling Hijack Guard (`structural_healer.rs`, `storage_ops_healer.rs`)**: Prevented `SemanticNode::find_node_mut` from absorbing container siblings (`image`, `ports`, `name`) under `- env:`.
  - **S1-by-Default Cross-Resource & Protocol Alignment (`crb_subject_healer.rs`, `rb_subject_healer.rs`, `ingress_tls_healer.rs`, `protocol_contract_healer.rs`)**: Gated fuzzy RBAC ServiceAccount and Ingress TLS rewrites behind explicit opt-in annotations (`Advisory [...]` by default) and preserved explicit `http2`, `h2c`, and `grpc-web` `appProtocol` values.
  - **Closed-World CRD & Tooling Schema Boundaries (`typo_healer.rs`, `enum_healer.rs`, `numeric_type_healer.rs`, `dangling_key_healer.rs`, `storage_ops_healer.rs`)**: Isolated external tooling configs (`kind.x-k8s.io`, `k3d.io`, `ctlptl.dev`, `eksctl.io`) and opaque CRD payload subtrees (`HelmRelease.spec.values`, `Kustomization.spec.postBuild`, `Promise.spec.workflows`) from built-in Kubernetes heuristics.
  - **Comment & Go-Template Safe Syntax Handling (`orphaned_indent_healer.rs`, `heal_cmd.rs`)**: Protected commented empty-flow lines (`# emptyDir: {}`) from `SYN-019` and validated `{{ ... }}` masked templates with `serde_yaml` before running raw-text heuristics.
  - **Safe `v1` Migrations & Post-Heal Authority Canary (`api_deprecation_healer.rs`, `heal_gates.rs`, `heal_writer.rs`)**: Guarded `CertificateSigningRequest` (`spec.signerName`) and Webhook `v1` migrations (`sideEffects`, `admissionReviewVersions`) and enforced fail-closed Post-Heal Authority Canary checks prior to preview or write.
  - **Minimal Diff Hygiene (`reconstructor.rs`, `heal_document.rs`)**: Preserved interior blank lines, exact inline `#` comment whitespace alignment, and leading `---` markers on single-document streams.

## [0.1.4] - 2026-11-27

### Added
- **10 Battlefield Audit & Enterprise GitOps Guardrails (Cohorts 01–04)**:
  - **Trap 1: Flow-Style Mapping Guard (`typo_healer.rs`)**: Preserves inline flow-style environment variables and port mappings (`- { name: PYTHONPATH, value: "..." }`).
  - **Trap 2: OpenShift Template Protection (`typo_dictionaries.rs`)**: Protects OpenShift `Template` root key `objects:` from false-positive coercion to `subjects:`.
  - **Trap 3: GA Service Specification Properties (`typo_dictionaries.rs`)**: Registered `internalTrafficPolicy`, `allocateLoadBalancerNodePorts`, `loadBalancerClass`, and `trafficDistribution` in `SERVICE_SPEC_KEYS`.
  - **Trap 4: Argo Events & Custom Scope Isolation (`typo_healer.rs`)**: Isolated `SERVICE_REFERENCE_KEYS` strictly to standard Ingress/Webhook paths; protected `ports: []` arrays from singular coercion.
  - **Trap 5: Service Port Item Protection (`typo_healer.rs`)**: Protected singular `port` inside service port items from singular/plural distortion.
  - **Trap 6: Scorecard Key Protection (`typo_healer.rs`)**: Protected Scorecard `stages:` from coercion to `status:`.
  - **Trap 7: Helm Template Indentation Preservation (`template_masker.rs`)**: Standalone Helm control lines (`{{- if ...}}`) preserve exact leading indentation, preventing premature block scalar termination.
  - **Trap 8: Remediation Token Unmasking (`cli/heal_cmd.rs`)**: Applied `unmask_template_expressions` on all remediation strings, preventing `__YAMLR_TPL_VAL_` leaks.
  - **Trap 9: POSIX Octal Sanitization (`storage_ops_healer.rs`)**: Restricts `STO-008` to quoted string literals (`"0755"`), leaving unquoted POSIX octal (`0555`, `0755`) intact to preserve human readability.
  - **Trap 10: Kustomize Patch Delta Detection (`job_contract_healer.rs`)**: Recognized partial Job podSpecs without `containers` as strategic merge patch deltas, skipping unwanted `restartPolicy` injection.
- **Enterprise Documentation Suite**:
  - `docs/HEALING_RULES.md`: Exhaustive reference of all healing rules, scorecard tiers, triggers, and safety gates.
  - `docs/CLI_REFERENCE.md`: Complete CLI manual covering `scan`, `heal`, `check`, `migrate`, `diagnose`, and exit code contracts.
  - `docs/ARCHITECTURE_MODEL.md`: Full architectural mental model and inter-file connective tissue map.

## [0.1.3] - 2026-11-25

### Added
- **5 Immunity Guardrails against Enterprise & Upstream Pitfalls**:
  - **ApiGroupGuard (`kind_healer.rs`)**: Custom Resource Definitions (CRDs) bearing non-standard API groups (e.g., `stable.example.com/v1`, `CronTab`) are strictly immune from false-positive Kind coercion to core Kubernetes resources (`CronJob`).
  - **GeneratedFileDetector (`cluster_dump_healer.rs`)**: Automated manifests marked with `controller-gen.kubebuilder.io/*`, `operator-sdk`, or `Code generated by ... DO NOT EDIT` are immune from live server-dump metadata stripping (`creationTimestamp: null`), preserving generator contracts.
  - **TemplateConditionalBranchGuard (`pdb_max_unavailable_healer.rs`)**: Unrendered Helm templates with Go template conditionals (`{{- if ... }}`) spanning `minAvailable` and `maxUnavailable` are immune from false-positive mutual-exclusion pruning.
  - **Zero-Behavioral-Mutation Gate (`volume_contract_healer.rs`)**: `hostPath.type: DirectoryOrCreate` injection strictly requires explicit opt-in annotation (`yamlr.dev/hostpath-type: "true"`), preventing unauthorized behavioral changes in production.
  - **BlockScalarVerbatimGuard (`block_scalar_healer.rs`)**: INI and section header lines (e.g., `[SERVICE]`, `[INPUT]`) within literal block scalars are protected from false-positive key interpretation, preserving raw configuration bodies verbatim.


### Added
- **Pre-Write Kubernetes Schema Invariant Gate & Delta Rule V1 \ V0 (cli/schema_gate.rs)**:
  - Closed-struct schema walk against official Kubernetes OpenAPI schemas enforcing semantic invariants (UnknownField, NullForStructure, TypeMismatch, ItemTypeMismatch, EmptySelector, SelectorMismatch).
  - Mathematical Delta Rule (V1 \ V0 = ∅): strictly prevents introducing structural regressions during healing while permitting pre-existing author-defined fields.
  - Per-document stream isolation via stream_document_slices: ensures a syntax error in document 1 does not invalidate baseline schema evaluation for subsequent valid documents.
  - Namespace-safe schema lookup: prevents core Kubernetes schemas from falsely matching external CRD groups (e.g. gateway.networking.k8s.io Gateway vs core Gateway).
  - CLI diagnostic flag yamlr heal --explain-gate <manifest> and configuration controls (schema_gate: off | shadow | enforce).
- **Schema-Guided Indentation Disambiguator (SYN-020, healers/indentation_disambiguator.rs)**:
  - Automatically heals ambiguous tab or off-by-one indentation errors on mapping keys by evaluating legal candidate indent levels against both parser validity and schema invariants.
  - Guarantees zero wrong-fixes: heals if and only if exactly one candidate satisfies the schema contract, failing closed otherwise.
- **Pre-Write Kubernetes Schema Invariant Gate (schemas/unknown_fields.rs, cli/heal_gates.rs)**:
  - Closed-struct map validation against official Kubernetes OpenAPI schemas: recursively walks the AST and flags unrecognized fields under schema-defined structs (e.g. 	argetPort or pp under spec).
  - Pre-write invariant verification in cli/heal_gates.rs guarantees zero 'valid YAML, invalid K8s' mutations ever touch disk.
- **Fail-Closed Semantic Type Gate for Unmutated Files (cli/heal_gates.rs, cli/heal_writer.rs)**:
  - Solves the 'valid YAML, invalid K8s' blind spot: when manifests are syntactically valid YAML but semantically broken (e.g. labels: app:web where a mapping is required), the engine reports fatal schema type mismatches and exits with non-zero exit code 4 instead of falsely exiting 0.
- **Over-Indented Sequence Bullet Parent Isolation (healers/sequence_indent_healer.rs)**:
  - Guards nested list items (nv:, ports:, olumeMounts:) from being mistakenly unindented to match ancestor list bullet prefixes with identical key names (- name:).
- **Zero Wrong-Fix Guarantee on Fault Injection Benchmark**:
  - Verified across all fault categories (tab, glued colon, indent+1, unclosed quote, unclosed flow, CRLF) with 0 wrong fixes, 0 silent failures, and 0 dropped comments.
- **Cross-Resource ConfigMap & Secret Key Reference Alignment (Rule REF-006)**:
  - Detects misspelled `configMapKeyRef.key` and `secretKeyRef.key` references preventing `CreateContainerConfigError` pod startup crashes.
  - Mathematical typo guard: Damerau-Levenshtein distance == 1, length >= 4, identical token count.
  - Strict digit sequence preservation: strictly forbids transposing or altering digits (e.g. `SHARD_12` vs `SHARD_21`).
  - Provider immutability: mutates only consumer workloads; provider ConfigMap/Secret AST is never altered.
  - Structured `.yamlr.yaml` opt-in (`allow-reference-alignment: true`) resolved from repository root; default is S0 explainable advisory.
- **Cross-Resource Ingress Backend Service Port Alignment (Rule NET-020)**:
  - Validates Ingress routing rules against exposed Service port definitions, catching 502/503 Bad Gateway errors.
  - Identifies container `targetPort` vs exposed Service `port` mismatches with clear diagnostic guidance.
  - Internal management port shield: warns against public exposure of administrative endpoints (`actuator`, `metrics`, `debug`, `pprof`).
  - Protocol-swap prohibition: strictly prevents swapping between HTTP/HTTPS, gRPC/gRPCs, or WS/WSS.
  - Safe bypass for `ExternalName` services and synthetic routing annotations (`use-annotation`, `ssl-redirect`).
- **Standalone Kubernetes API Migration Engine (`yamlr migrate`)**:
  - Dedicated preview-first command for modernizing deprecated and retired Kubernetes APIs (`extensions/v1beta1`, `networking.k8s.io/v1beta1`, `policy/v1beta1`).
  - Enforces zero-side-effect mandate: strictly upgrades deprecated API versions without injecting unrequested limits, probes, or security contexts.
  - Supports `--to <VERSION>`, `--diff`, `--apply`, and `--no-backup`.
- **Pre-Write Invariant Verification Gates (`heal_writer.rs`)**:
  - Bounded YAML syntax validation: eliminates infinite loops on invalid original YAML (such as tabs).
  - Non-empty AST check: prevents accidental file truncation.
  - Runtime comment preservation: strictly aborts write if `healed_comments < orig_comments`.
  - ConfigMap/Secret payload immutability: verifies raw data blocks remain 100% byte-for-byte identical.
  - In-memory double-pass idempotency check: ensures mathematical stability (`heal(heal(M)) == heal(M)`) while filtering out non-mutating advisories.
  - Concurrency lock: verifies file was not modified on disk between read and write.
- **In-Toto SLSA v0.2 Provenance Bundles**:
  - Cryptographic attestation generation encapsulating canonical SHA-256 manifest digests and SLSA v0.2 predicate statements (`create_manifest_provenance_bundle`).
- **POSIX Process Exit Code 4**:
  - Dedicated exit code `4` (`EXIT_SYNTAX_ERROR`) for unfixable syntax or invalid original YAML that cannot be safely healed.
- **Default Advisory Mode Visibility**:
  - Surfaced reference advisories across both `yamlr scan` (as CI/CD warnings) and `yamlr heal` (as visible `[ADVISORY]` logs without mutating files).

### Fixed
- **Payload Immutability Gate Block Scalar Preservation**: Fixed false abort (exit 4) where literal block scalars (`|`, `>`) containing `#` lines (e.g. bash scripts in ConfigMaps) were improperly isolated as YAML comments. Block scalars now strictly preserve literal `#` content as continuation shards per YAML 1.2 §8.1.1.
- **Scan Severity Threshold & Text Status Alignment**:
  - `scan --fail-on` now accepts DevOps severity aliases (`high`, `critical`, `medium`, `low`) alongside standard levels (`error`, `warning`, `note`, `info`, `any`, `none`).
  - Terminal scan report outputs `[WARN]` (instead of `[FAIL]`) when findings are below the `--fail-on` threshold, aligning status text with exit code 0.
- **Documentation & Benchmark Truth Alignment**:
  - `docs/GOLDEN_CORPUS_REPORT.md` and `website/docs/GOLDEN_CORPUS_REPORT.md` latency claims aligned with `docs/BENCHMARK_REPORT.md` (marked pending independent multi-environment harness).
  - Documented explicit `<filename>.bak` safety backup suffix for `yamlr migrate --apply` and recommended adding `*.bak` to `.gitignore`.
- **Infinite CPU Hang on Invalid Tabs**: Replaced unbounded iterator in `verify_payload_immutability` with `parse_docs_bounded`.
- **Idempotency Gate Fail-Closed Contract**: Hardened `is_non_mutating_finding` to fail closed by strictly matching verified advisory, notice, auditor, and warning prefixes rather than relying on inverse remediation filtering. Added catalog-wide test verifying that 100% of mutation messages across all 91 healers start with `Remediation [`.
- **Bare UTF-16 BOM Fail-Closed Consistency**: Fixed bare 2-byte BOM payload handling (`transcode_utf16_to_utf8`) to return `None` when content is empty, ensuring `scan` (exit 2), `check` (exit 4), and `heal` (exit 4) all uniformly fail closed on non-manifest byte streams.
- **Cryptographic License Enforcement & Anti-Tamper Hardening**: Sealed the public key root of trust against unauthenticated environment overrides in production and release binaries. `active_license_public_key()` strictly enforces the embedded official public key, rejecting forged enterprise tokens and preventing unauthorized self-minted licensing bypasses.
- **Idempotency Gate Advisory False-Positives**: Pass-2 idempotency check now filters out non-mutating auditor advisories (e.g. mutable image tags).
- **Symlink Target Preservation**: Atomic write logic preserves symlink pointers and writes healed content directly to canonical targets.
- **User Backup File Collision Safety**: Guaranteed preservation of user pre-existing `.bak` files during migration and healing.

## [0.1.0] - 2026-04-06

### Added
- **Native Systems Healing Core**:
  - Zero-comment-loss native lexer and AST structurer for Kubernetes manifests.
  - Autonomous healing engine supporting 79 Kubernetes production failure traps.
  - Cross-resource relational resolution (Services, Deployments, RBAC, PDBs, Ingresses, NetworkPolicies).
- **Multi-Platform Native Binaries**:
  - Pre-compiled static binaries for Linux (x86_64, aarch64), macOS (Intel, Apple Silicon), and Windows (x86_64).
- **Ecosystem Tooling**:
  - Model Context Protocol (MCP) server for autonomous AI coding agents (`yamlr mcp`).
  - Language Server Protocol (LSP) daemon for IDE integration (`yamlr lsp`).
  - GitHub Actions and Git pre-commit hook integrations.
