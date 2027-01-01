class Bidirekt < Formula
  desc "CLI for Bidirekt, bidirectional contract testing"
  homepage "https://bidirekt.com"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/bidirekt/cli/releases/download/v0.10.0/bidirekt_0.10.0_darwin_arm64.tar.gz"
      sha256 "5f688e285d3603d368b4ba5680e508687e796d8f25209e9ac6e4d831af83a9f4"
    end
    on_intel do
      url "https://github.com/bidirekt/cli/releases/download/v0.10.0/bidirekt_0.10.0_darwin_amd64.tar.gz"
      sha256 "e3c44b2165d6bc7dcbf1c9bc415587858277bf9f07e8539c0251c8de72495589"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bidirekt/cli/releases/download/v0.10.0/bidirekt_0.10.0_linux_arm64.tar.gz"
      sha256 "bc76353800aa2c38b05eaf108bec4a4154c94c7584b0752f00005edfcab1a0c9"
    end
    on_intel do
      url "https://github.com/bidirekt/cli/releases/download/v0.10.0/bidirekt_0.10.0_linux_amd64.tar.gz"
      sha256 "e69058a1ab8e59f2b873ed6f618ca1adebedfbe80b817d3b3848ab150be16cbd"
    end
  end

  def install
    bin.install "bidirekt"
  end

  test do
    assert_match "bidirekt version #{version}", shell_output("#{bin}/bidirekt --version")
  end
end
