class BidirektBroker < Formula
  desc "Self-hosted broker for bidirectional contract testing"
  homepage "https://bidirekt.com"
  license "BUSL-1.1"

  on_macos do
    on_arm do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.8.0/bidirekt-broker_0.8.0_darwin_arm64.tar.gz"
      sha256 "bbdc005c4c6264e6ec3e28f112ceb7eae3727cdd4326e96d5af7ed917dee9c9b"
    end
    on_intel do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.8.0/bidirekt-broker_0.8.0_darwin_amd64.tar.gz"
      sha256 "603820e78045513c2bd822396eb30705b32da1f771cdb59d3179a062e5ffb8f8"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.8.0/bidirekt-broker_0.8.0_linux_arm64.tar.gz"
      sha256 "19ad1c752a37752a1331dd107f8d0e6f11c054053a400b9960ca89605f433f6c"
    end
    on_intel do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.8.0/bidirekt-broker_0.8.0_linux_amd64.tar.gz"
      sha256 "c9487c4e1dbe7bb06ac7bb96dece32760743a27c61a7aa76aa01a76ea3f3cff6"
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
