class Bidirekt < Formula
  desc "CLI for Bidirekt, bidirectional contract testing"
  homepage "https://bidirekt.com"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/bidirekt/cli/releases/download/v0.9.0/bidirekt_0.9.0_darwin_arm64.tar.gz"
      sha256 "43d8866fee0139b1d4c2b141d5518603802a232819c80fc0e454d44c539c8558"
    end
    on_intel do
      url "https://github.com/bidirekt/cli/releases/download/v0.9.0/bidirekt_0.9.0_darwin_amd64.tar.gz"
      sha256 "972b455ad92c02804bb0afbb024cf0c94f86b1c6930e3ca7746d175d457f4029"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bidirekt/cli/releases/download/v0.9.0/bidirekt_0.9.0_linux_arm64.tar.gz"
      sha256 "2fc221e9bd4475f3e52e4f1a473166e311b934e757b86a9edc077e7a29a681d0"
    end
    on_intel do
      url "https://github.com/bidirekt/cli/releases/download/v0.9.0/bidirekt_0.9.0_linux_amd64.tar.gz"
      sha256 "32173cde0ec7528324e29298838ee66794844700824254f0621968e68312612c"
    end
  end

  def install
    bin.install "bidirekt"
  end

  test do
    assert_match "bidirekt version #{version}", shell_output("#{bin}/bidirekt --version")
  end
end
