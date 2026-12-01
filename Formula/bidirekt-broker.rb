class BidirektBroker < Formula
  desc "Self-hosted broker for bidirectional contract testing"
  homepage "https://bidirekt.com"
  license "BUSL-1.1"

  on_macos do
    on_arm do
      url "https://github.com/bidirekt/broker/releases/download/v0.6.0/bidirekt-broker_0.6.0_darwin_arm64.tar.gz"
      sha256 "f25b1a2649ec90d431c0406ceb42170b4ce4a27164e82f6572f286ec6b7caa1b"
    end
    on_intel do
      url "https://github.com/bidirekt/broker/releases/download/v0.6.0/bidirekt-broker_0.6.0_darwin_amd64.tar.gz"
      sha256 "c1c755fc71ed03ad5195e0b78dce16c1962604d93261465138fb9669751e94ec"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bidirekt/broker/releases/download/v0.6.0/bidirekt-broker_0.6.0_linux_arm64.tar.gz"
      sha256 "9bd85b9bd7cfa34f6cdb0b86dd3199183f7521036020470729484d200c6a5830"
    end
    on_intel do
      url "https://github.com/bidirekt/broker/releases/download/v0.6.0/bidirekt-broker_0.6.0_linux_amd64.tar.gz"
      sha256 "bc479689c69fe62462527371386f8ce7b7e176cdc1c7e44194bd441017b71114"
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
