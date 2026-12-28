class Bidirekt < Formula
  desc "CLI for Bidirekt, bidirectional contract testing"
  homepage "https://bidirekt.com"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/bidirekt/cli/releases/download/v0.9.2/bidirekt_0.9.2_darwin_arm64.tar.gz"
      sha256 "20c8806ac98360e2208650ab8dc12e494765abee7bf1a12bd0bd97f379b5d107"
    end
    on_intel do
      url "https://github.com/bidirekt/cli/releases/download/v0.9.2/bidirekt_0.9.2_darwin_amd64.tar.gz"
      sha256 "2a8d98d13de321422aa1efc975ce9b9883c356a217078b01f6252793c247b697"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bidirekt/cli/releases/download/v0.9.2/bidirekt_0.9.2_linux_arm64.tar.gz"
      sha256 "c55b03706441b1642c0a69b70b09f8c670107c8250a10bba0c44329ccdacc5dd"
    end
    on_intel do
      url "https://github.com/bidirekt/cli/releases/download/v0.9.2/bidirekt_0.9.2_linux_amd64.tar.gz"
      sha256 "9c57532bc5e48d31bb59be4b0fb967045574b41de6a7e47f95186d9e54a7453d"
    end
  end

  def install
    bin.install "bidirekt"
  end

  test do
    assert_match "bidirekt version #{version}", shell_output("#{bin}/bidirekt --version")
  end
end
