# typed: false
# frozen_string_literal: true

# Homebrew Formula for Yamlr
# Install via: brew install yamlr/tap/yamlr
class Yamlr < Formula
  desc "Reconcile and repair Kubernetes configurations before deployment"
  homepage "https://yamlr.dev"
  version "0.1.6"
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://get.yamlr.dev/v#{version}/yamlr-macos-aarch64.tar.gz"
      sha256 "530dba44fc1fc767f1e45ad885f7fda42bfa66fd48cda44cc3acd30b01de677d"
    else
      url "https://get.yamlr.dev/v#{version}/yamlr-macos-x86_64.tar.gz"
      sha256 "016c778ce62c4cef05707684117fc03ab81390e383e013213a580b7226ef78da"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://get.yamlr.dev/v#{version}/yamlr-linux-aarch64.tar.gz"
      sha256 "7088c8a2ccc8186695c9d30d6d30a9f1fd4652e95916def9d9d5d9e350de604f"
    else
      url "https://get.yamlr.dev/v#{version}/yamlr-linux-x86_64.tar.gz"
      sha256 "d189ef8fff3873c57fa5848851b37aa09243fc416a205f0b3a5a660ce300e871"
    end
  end

  def install
    bin.install "yamlr"
  end

  test do
    assert_match "Configuration Resolution Plane", shell_output("#{bin}/yamlr --help")
  end
end
