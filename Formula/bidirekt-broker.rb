class BidirektBroker < Formula
  desc "Self-hosted broker for bidirectional contract testing"
  homepage "https://bidirekt.com"
  license "BUSL-1.1"

  on_macos do
    on_arm do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.7.1/bidirekt-broker_0.7.1_darwin_arm64.tar.gz"
      sha256 "f60a1e87a38ece8a807e1f33916944a01b26e1ddc1c5741d90cf39a757270a77"
    end
    on_intel do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.7.1/bidirekt-broker_0.7.1_darwin_amd64.tar.gz"
      sha256 "db171a261859b6f19137d08ede41c1d64dea2b764c616364b23f5438f09f0893"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.7.1/bidirekt-broker_0.7.1_linux_arm64.tar.gz"
      sha256 "e3c2d410c833cee8bfc7c4afbeddd690c8d8afbd4117e224efef295f743e4bdb"
    end
    on_intel do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.7.1/bidirekt-broker_0.7.1_linux_amd64.tar.gz"
      sha256 "8353772571eff66fced8f8526f9ee6c671f0e5c6150cd6f30c4136b7da1e0f73"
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
