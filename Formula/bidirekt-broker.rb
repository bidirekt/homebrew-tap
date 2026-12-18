class BidirektBroker < Formula
  desc "Self-hosted broker for bidirectional contract testing"
  homepage "https://bidirekt.com"
  license "BUSL-1.1"

  on_macos do
    on_arm do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.10.1/bidirekt-broker_0.10.1_darwin_arm64.tar.gz"
      sha256 "a867c47f3387f67ccc1ce8381ee2ac738b67f4306c6886b78235dc4e17ec3674"
    end
    on_intel do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.10.1/bidirekt-broker_0.10.1_darwin_amd64.tar.gz"
      sha256 "c35f5082bcb25f91230ba6f2e83b472f7d91d5da555846f62577e365efeb9454"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.10.1/bidirekt-broker_0.10.1_linux_arm64.tar.gz"
      sha256 "1f0b9c30386f056edcb2e76b5607f92bf5240cb342bb9e3683e75f266f681eef"
    end
    on_intel do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.10.1/bidirekt-broker_0.10.1_linux_amd64.tar.gz"
      sha256 "8fb616950a83e3acfecbe10e2e689509ac2ddc47c76ea4ef700bcf73264924ea"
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
