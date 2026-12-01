# typed: false
# frozen_string_literal: true

# Homebrew Formula for Yamlr
# Install via: brew install yamlr/tap/yamlr
class Yamlr < Formula
  desc "Reconcile and repair Kubernetes configurations before deployment"
  homepage "https://yamlr.dev"
  version "0.1.5"
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://get.yamlr.dev/v#{version}/yamlr-macos-aarch64.tar.gz"
      sha256 "df909df1ffc9f1350cb37da4d7304b685631c7e4036cc2c78465f7325c28c7c9"
    else
      url "https://get.yamlr.dev/v#{version}/yamlr-macos-x86_64.tar.gz"
      sha256 "5ce59c05c9253e32dda01c771629452a7bed24e2f8a238a995d807ac6c21e92b"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://get.yamlr.dev/v#{version}/yamlr-linux-aarch64.tar.gz"
      sha256 "058184cc521c6a53555096180e60af678cac2da3f72701e05656f540a737c85d"
    else
      url "https://get.yamlr.dev/v#{version}/yamlr-linux-x86_64.tar.gz"
      sha256 "6c430b70cb48fe1caafbda093936404fc7b00fd2ad31de8d5d036a50b91ef337"
    end
  end

  def install
    bin.install "yamlr"
  end

  test do
    assert_match "Configuration Resolution Plane", shell_output("#{bin}/yamlr --help")
  end
end
