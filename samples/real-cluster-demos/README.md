# Real-Cluster Kubernetes Demos (`kind` v1.34.3)

Ten surgical end-to-end demonstrations verified against live local `kind` clusters (`avatar`, `dark-knight`, and `house-of-kubes`), progressing from basic schema fixes to cross-resource 503 outages, Pod Security Admission, `v1.36` security hazards, and multi-cluster GitOps workflows.

| # | Scenario | Cluster | Failure / Catch Demonstrated |
|:--|:--|:--|:--|
| `01` | [01_schema_types_and_enum](01_schema_types_and_enum) | `avatar` | API server rejects quoted `replicas: "2"`, lowercase `protocol: tcp`, and deprecated `beta.kubernetes.io/os`; healed with comments preserved. |
| `02` | [02_removed_ingress_v1beta1](02_removed_ingress_v1beta1) | `avatar` | Cluster rejects removed `networking.k8s.io/v1beta1` `Ingress`; migrated to `v1` (`service.name`/`port.number`, `pathType: Prefix`). |
| `03` | [03_removed_pdb_v1beta1](03_removed_pdb_v1beta1) | `avatar` | Cluster rejects removed `policy/v1beta1` `PodDisruptionBudget`; semantic selector check guards promotion to `policy/v1`. |
| `04` | [04_removed_hpa_v2beta2](04_removed_hpa_v2beta2) | `avatar` | Cluster rejects removed `autoscaling/v2beta2` `HPA`; upgraded to `autoscaling/v2` resource target schema. |
| `05` | [05_silent_service_selector_blackhole](05_silent_service_selector_blackhole) | `dark-knight` | `kubectl apply` **succeeds**, leaving `0 Endpoints` (`<none>`) due to selector typo + `targetPort` mismatch; healed cross-file cleanly. |
| `06` | [06_pod_security_restricted_admission](06_pod_security_restricted_admission) | `dark-knight` | Namespace enforces `PodSecurity restricted`; Pod rejected until `yamlr.dev/harden: "true"` injects CIS/PSA controls and reaches `1/1 Running`. |
| `07` | [07_resource_units_and_inverted_bounds](07_resource_units_and_inverted_bounds) | `dark-knight` | Fatal millibyte unit (`512m` vs `64Mi` request) rejected on admission; healed to `512Mi`. |
| `08` | [08_job_contract_and_emptydir_medium](08_job_contract_and_emptydir_medium) | `dark-knight` | `Job` `restartPolicy: Always` rejected and `emptyDir.medium: memory` normalized to `Memory`. |
| `09` | [09_k8s_v136_gitrepo_and_external_ips](09_k8s_v136_gitrepo_and_external_ips) | `house-of-kubes` | `SEC-024` (`gitRepo` CVE/removal) and `NET-022` (`Service.spec.externalIPs` CVE-2020-8554) flagged cleanly with non-mutating advisories. |
| `10` | [10_multi_repo_gitops_fleet](10_multi_repo_gitops_fleet) | `avatar`, `dark-knight`, `house-of-kubes` | Three GitOps repos reconciled cleanly and deployed across all 3 live `kind` clusters. |
