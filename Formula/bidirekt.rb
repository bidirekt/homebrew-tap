class Bidirekt < Formula
  desc "CLI for Bidirekt, bidirectional contract testing"
  homepage "https://bidirekt.com"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/bidirekt/cli/releases/download/v0.5.0/bidirekt_0.5.0_darwin_arm64.tar.gz"
      sha256 "8edebc63eec77944116bcfb1eade333f2b6fa7522cb691058c61d3cfe85c834c"
    end
    on_intel do
      url "https://github.com/bidirekt/cli/releases/download/v0.5.0/bidirekt_0.5.0_darwin_amd64.tar.gz"
      sha256 "bfa864d19af9a34a09bf52d5af6b2a7a715ae0d470c8425b24672cd57349f371"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bidirekt/cli/releases/download/v0.5.0/bidirekt_0.5.0_linux_arm64.tar.gz"
      sha256 "c96586a3313b819e5bc033c7a6d4ffb70488e7ad459cf16c7727c7999e2dc5e9"
    end
    on_intel do
      url "https://github.com/bidirekt/cli/releases/download/v0.5.0/bidirekt_0.5.0_linux_amd64.tar.gz"
      sha256 "81fd6ccbafd1bf7b1df8a25e2a28399fa08f37b72886fe822b391ff688ea0ddd"
    end
  end

  def install
    bin.install "bidirekt"
  end

  test do
    assert_match "bidirekt version #{version}", shell_output("#{bin}/bidirekt --version")
  end
end
