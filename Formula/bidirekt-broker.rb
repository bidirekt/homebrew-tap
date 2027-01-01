class BidirektBroker < Formula
  desc "Self-hosted broker for bidirectional contract testing"
  homepage "https://bidirekt.com"
  license "BUSL-1.1"

  on_macos do
    on_arm do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.14.1/bidirekt-broker_0.14.1_darwin_arm64.tar.gz"
      sha256 "8ca528a47af4074a9c7fddbda8dfdc5672327357f566b0c7520c793b87314a00"
    end
    on_intel do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.14.1/bidirekt-broker_0.14.1_darwin_amd64.tar.gz"
      sha256 "08ef8890e6448fe83c9d081a91d3993b3c82c7c3b3fcc4c42bc8178ecfc6ac6d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.14.1/bidirekt-broker_0.14.1_linux_arm64.tar.gz"
      sha256 "437cd7c59147690ca55520350962bbf45045e6133e02adcfd6665d0ecc4bed06"
    end
    on_intel do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.14.1/bidirekt-broker_0.14.1_linux_amd64.tar.gz"
      sha256 "1af6608a6885d3faa28e2e87b2ce616a8a6cc96ffec40c8adb616b782d381585"
    end
  end

  def install
    bin.install "bidirekt-broker"
    (libexec/"bidirekt-broker-service").write <<~SH
      #!/bin/sh
      # Runs the broker as a Homebrew service. On the first start it writes a
      # default config, with a generated token signing key, if there is none.
      set -eu
      config="#{etc}/bidirekt/broker.env"
      if [ ! -f "$config" ]; then
        mkdir -p "$(dirname "$config")"
        umask 077
        cat >"$config" <<EOF
      BIDIREKT_DATABASE_URL=postgres://localhost:5432/bidirekt?sslmode=disable
      BIDIREKT_PUBLIC_URL=http://localhost:8080
      BIDIREKT_LISTEN_ADDR=127.0.0.1:8080
      BIDIREKT_TOKEN_SIGNING_KEY=$(openssl rand -base64 32)
      EOF
      fi
      set -a
      . "$config"
      set +a
      exec "#{opt_bin}/bidirekt-broker"
    SH
    chmod 0755, libexec/"bidirekt-broker-service"
  end

  def caveats
    <<~EOS
      The broker needs a Postgres database, which it migrates on start:
        createdb bidirekt

      To start it now and at login:
        brew services start bidirekt-broker

      The first start writes its settings, with a generated signing key, to
        #{etc}/bidirekt/broker.env
      Edit that file and restart to change the database or the port.

      Then open http://localhost:8080 to create the admin.
      After `brew upgrade bidirekt-broker`, restart it:
        brew services restart bidirekt-broker
    EOS
  end

  service do
    run opt_libexec/"bidirekt-broker-service"
    keep_alive true
    log_path var/"log/bidirekt-broker.log"
    error_log_path var/"log/bidirekt-broker.log"
  end

  test do
    assert_match "BIDIREKT_PUBLIC_URL is required", shell_output("#{bin}/bidirekt-broker 2>&1", 1)
  end
end
