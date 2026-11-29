class BidirektBroker < Formula
  desc "Self-hosted broker for bidirectional contract testing"
  homepage "https://bidirekt.com"
  license "BUSL-1.1"

  on_macos do
    on_arm do
      url "https://github.com/bidirekt/broker/releases/download/v0.5.0/bidirekt-broker_0.5.0_darwin_arm64.tar.gz"
      sha256 "bbd1ca2713488a1ebc0ab551c740dba169bd7d84ba817d0f3ce1a369b762e727"
    end
    on_intel do
      url "https://github.com/bidirekt/broker/releases/download/v0.5.0/bidirekt-broker_0.5.0_darwin_amd64.tar.gz"
      sha256 "97107feb84658025c11f1dbb0165ea1af5e6aa850c1b577d83e67ff72b5881c4"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bidirekt/broker/releases/download/v0.5.0/bidirekt-broker_0.5.0_linux_arm64.tar.gz"
      sha256 "6f5086ec26c8dc02b459f9f5c0b352e744e1c25d77d155f0c3c0d8face1b54fe"
    end
    on_intel do
      url "https://github.com/bidirekt/broker/releases/download/v0.5.0/bidirekt-broker_0.5.0_linux_amd64.tar.gz"
      sha256 "0bc99cc982dc32fe634d870dab2af67d90a968b208881b72a5b5362c9e9e7a5f"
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
