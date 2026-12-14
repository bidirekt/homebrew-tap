class BidirektBroker < Formula
  desc "Self-hosted broker for bidirectional contract testing"
  homepage "https://bidirekt.com"
  license "BUSL-1.1"

  on_macos do
    on_arm do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.9.0/bidirekt-broker_0.9.0_darwin_arm64.tar.gz"
      sha256 "0049f6bcc3cc7b8745b7e416b56a7a9e0ff7ada0fc66959de299cda795646dfd"
    end
    on_intel do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.9.0/bidirekt-broker_0.9.0_darwin_amd64.tar.gz"
      sha256 "c4b5355819c4e70b5fccfa88df640da9a919715d9e5c3124103a18ac36afcc68"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.9.0/bidirekt-broker_0.9.0_linux_arm64.tar.gz"
      sha256 "780a0a0a917c9c68ba4c8fbd0fbfba66ed22c3cd2630b4d8da4aae322b201e32"
    end
    on_intel do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.9.0/bidirekt-broker_0.9.0_linux_amd64.tar.gz"
      sha256 "0fe47817a28342c231f6c71c79e3a7df654e494cae6202acbf3661316d7e486c"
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
