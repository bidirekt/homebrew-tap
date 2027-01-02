class BidirektBroker < Formula
  desc "Self-hosted broker for bidirectional contract testing"
  homepage "https://bidirekt.com"
  license "BUSL-1.1"

  on_macos do
    on_arm do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.15.0/bidirekt-broker_0.15.0_darwin_arm64.tar.gz"
      sha256 "deb840380e6dded86c366d5c17f89f907d8b4e13ff8b11351ee93acf4af4a5d0"
    end
    on_intel do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.15.0/bidirekt-broker_0.15.0_darwin_amd64.tar.gz"
      sha256 "1e04f1b8ec60e08df876d0d41ad82f5006581ef9dce01cbca9c9467bd7903f37"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.15.0/bidirekt-broker_0.15.0_linux_arm64.tar.gz"
      sha256 "9dde15ac14e137927f0d778584c43de522b3c056ec6c8a5c4807467140d3092d"
    end
    on_intel do
      url "https://github.com/bidirekt/bidirekt/releases/download/v0.15.0/bidirekt-broker_0.15.0_linux_amd64.tar.gz"
      sha256 "30f726b6150d762cd8113238c3f4811b191df4994e1c9800f0e981288dc23879"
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
