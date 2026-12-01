class Bidirekt < Formula
  desc "CLI for Bidirekt, bidirectional contract testing"
  homepage "https://bidirekt.com"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/bidirekt/cli/releases/download/v0.6.0/bidirekt_0.6.0_darwin_arm64.tar.gz"
      sha256 "2c9213b41a668c71bcc05d31398861b52cefba0933d1bb69f3d561ab72b92493"
    end
    on_intel do
      url "https://github.com/bidirekt/cli/releases/download/v0.6.0/bidirekt_0.6.0_darwin_amd64.tar.gz"
      sha256 "636f47ea6354373f9d1673d5da221c075432ebf5ae49da340af5fc39f5fd6fd6"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bidirekt/cli/releases/download/v0.6.0/bidirekt_0.6.0_linux_arm64.tar.gz"
      sha256 "3429626ebe5434c978a7656d8bbbcca49104dacceb4dcfc41d7c80948e8258a6"
    end
    on_intel do
      url "https://github.com/bidirekt/cli/releases/download/v0.6.0/bidirekt_0.6.0_linux_amd64.tar.gz"
      sha256 "4ff563ed866f5749ac59ca12991035d2311437353a36b160f5e1495725cb084e"
    end
  end

  def install
    bin.install "bidirekt"
  end

  test do
    assert_match "bidirekt version #{version}", shell_output("#{bin}/bidirekt --version")
  end
end
