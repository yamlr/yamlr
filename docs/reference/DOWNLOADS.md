# Downloads & Installation

Install Yamlr via PyPI, Homebrew, verified installer scripts, container image, VS Code Marketplace, or pre-built release archives.

---

## Package Managers & Official Channels

| Channel | Platforms | Command |
|:--|:--|:--|
| **PyPI** | macOS, Linux, Windows | `pip install yamlr` |
| **Homebrew** | macOS, Linux | `brew install yamlr/tap/yamlr` |
| **VS Code Extension** | macOS, Linux, Windows | `code --install-extension yamlr.yamlr-k8s` |
| **Docker (GHCR)** | Linux `amd64` / `arm64` | `docker pull ghcr.io/yamlr/yamlr:v0.1.7` |

---

## Direct Verified Installer Scripts

Both installer scripts download the pinned release archive, verify its SHA-256 checksum, and check signed GitHub release attestation automatically:

**macOS & Linux (`bash` / `sh`):**
```bash
curl -fsSL https://get.yamlr.dev/install.sh | sh
```

**Windows (PowerShell):**
```powershell
irm https://get.yamlr.dev/install.ps1 | iex
```

---

## Direct Static Archives (`v0.1.7`)

Static archives and [checksums.txt](https://get.yamlr.dev/v0.1.7/checksums.txt) are hosted on the official CDN and [GitHub Releases](https://github.com/yamlr/yamlr/releases/tag/v0.1.7):

| Platform | Architecture | Release Asset |
|:--|:--|:--|
| **Windows** | `x86_64` | [yamlr-windows-x86_64.zip](https://get.yamlr.dev/v0.1.7/yamlr-windows-x86_64.zip) |
| **Linux** | `x86_64` | [yamlr-linux-x86_64.tar.gz](https://get.yamlr.dev/v0.1.7/yamlr-linux-x86_64.tar.gz) |
| **Linux** | `aarch64` | [yamlr-linux-aarch64.tar.gz](https://get.yamlr.dev/v0.1.7/yamlr-linux-aarch64.tar.gz) |
| **macOS** | `x86_64` (Intel) | [yamlr-macos-x86_64.tar.gz](https://get.yamlr.dev/v0.1.7/yamlr-macos-x86_64.tar.gz) |
| **macOS** | `aarch64` (Apple Silicon) | [yamlr-macos-aarch64.tar.gz](https://get.yamlr.dev/v0.1.7/yamlr-macos-aarch64.tar.gz) |
| **VS Code VSIX** | All platforms | [yamlr-k8s-0.1.7.vsix](https://get.yamlr.dev/v0.1.7/yamlr-k8s-0.1.7.vsix) |

---

## Verify Installation

Confirm the CLI binary is available on your `PATH` and inspect local environment diagnostics:

```bash
yamlr --version
yamlr doctor
```
