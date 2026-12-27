class BidirektBroker < Formula
  desc "Self-hosted broker for bidirectional contract testing"
  homepage "https://bidirekt.com"
  license "BUSL-1.1"

  on_macos do
    on_arm do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.11.0/bidirekt-broker_0.11.0_darwin_arm64.tar.gz"
      sha256 "a660e13b08ba20117cf2c0ad1d59f2c95ceefe39c66e60d16f76f80511515174"
    end
    on_intel do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.11.0/bidirekt-broker_0.11.0_darwin_amd64.tar.gz"
      sha256 "f85fe481f9d16441d33ad7b8a6879c75b4a6b26e52860731f726c671125ef009"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.11.0/bidirekt-broker_0.11.0_linux_arm64.tar.gz"
      sha256 "f05fb7f12a621b4eaf334d79c26e8109d64285e63500a87cc2f1a4f9da7fe73f"
    end
    on_intel do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.11.0/bidirekt-broker_0.11.0_linux_amd64.tar.gz"
      sha256 "c6c22f64092e2c3706ed5a4a1c5f6775ea419889c72b12b0d51b40332bd82887"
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
