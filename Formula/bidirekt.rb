class Bidirekt < Formula
  desc "CLI for Bidirekt, bidirectional contract testing"
  homepage "https://bidirekt.com"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/bidirekt/cli/releases/download/v0.9.1/bidirekt_0.9.1_darwin_arm64.tar.gz"
      sha256 "bd256850a1c5694246cda6e97557c5bdff366d02019c558ffa96efc314712806"
    end
    on_intel do
      url "https://github.com/bidirekt/cli/releases/download/v0.9.1/bidirekt_0.9.1_darwin_amd64.tar.gz"
      sha256 "50a6be49765b8e70ec45cd6200bdd1919fec9362c463b2a1d42e0a263237f716"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bidirekt/cli/releases/download/v0.9.1/bidirekt_0.9.1_linux_arm64.tar.gz"
      sha256 "bad99d5cc17218af8df5483b6c9711f9fe4e2f3bc95ae45e9849e3dc59ac4a17"
    end
    on_intel do
      url "https://github.com/bidirekt/cli/releases/download/v0.9.1/bidirekt_0.9.1_linux_amd64.tar.gz"
      sha256 "6520e1d8a6f5a0bd620d9f06da9b17993a1c96f5b8860b26ccefb6e30e6b8ad5"
    end
  end

  def install
    bin.install "bidirekt"
  end

  test do
    assert_match "bidirekt version #{version}", shell_output("#{bin}/bidirekt --version")
  end
end
