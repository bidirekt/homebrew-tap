class Bidirekt < Formula
  desc "CLI for Bidirekt, bidirectional contract testing"
  homepage "https://bidirekt.com"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/bidirekt/cli/releases/download/v0.8.0/bidirekt_0.8.0_darwin_arm64.tar.gz"
      sha256 "01b549daefb5bc7c444f321c39656925fa76bc6db77be798f0eafb39866bfc85"
    end
    on_intel do
      url "https://github.com/bidirekt/cli/releases/download/v0.8.0/bidirekt_0.8.0_darwin_amd64.tar.gz"
      sha256 "54df461720eb3d1e459d6549e24d9b8365530e3d4f4769c82838e37f282ae6c8"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bidirekt/cli/releases/download/v0.8.0/bidirekt_0.8.0_linux_arm64.tar.gz"
      sha256 "ff02b5a2f0c65e8d9aded754cb7169aae5ff06d09c34cf7d47943d54d0ab2ee2"
    end
    on_intel do
      url "https://github.com/bidirekt/cli/releases/download/v0.8.0/bidirekt_0.8.0_linux_amd64.tar.gz"
      sha256 "293e55381fea037c5d0ec4d73f74d60530a3f7b70b163d94c41d8575b643fd09"
    end
  end

  def install
    bin.install "bidirekt"
  end

  test do
    assert_match "bidirekt version #{version}", shell_output("#{bin}/bidirekt --version")
  end
end
