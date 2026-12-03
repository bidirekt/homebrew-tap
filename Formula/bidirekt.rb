class Bidirekt < Formula
  desc "CLI for Bidirekt, bidirectional contract testing"
  homepage "https://bidirekt.com"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/bidirekt/cli/releases/download/v0.7.0/bidirekt_0.7.0_darwin_arm64.tar.gz"
      sha256 "97a5f8a27c86dfc364c0b6ee7b6edd1f5b3326f79c69a0a7dd3355618d6a7308"
    end
    on_intel do
      url "https://github.com/bidirekt/cli/releases/download/v0.7.0/bidirekt_0.7.0_darwin_amd64.tar.gz"
      sha256 "1c27b680488e8f46c8ea4d5d7845664e0ff1818ecc9570fe3f4d79d4becdb712"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bidirekt/cli/releases/download/v0.7.0/bidirekt_0.7.0_linux_arm64.tar.gz"
      sha256 "59a9ec94744ed3311bc0beb9b8d7dfc661d7d6717ab640960d7a22dcaf1adfec"
    end
    on_intel do
      url "https://github.com/bidirekt/cli/releases/download/v0.7.0/bidirekt_0.7.0_linux_amd64.tar.gz"
      sha256 "bcd2b63b94a75f1805ce97fb34aa5e6c87c125a500b13099c9ed5eb20ab9f645"
    end
  end

  def install
    bin.install "bidirekt"
  end

  test do
    assert_match "bidirekt version #{version}", shell_output("#{bin}/bidirekt --version")
  end
end
