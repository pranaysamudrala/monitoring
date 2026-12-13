#!/usr/bin/env bash
# Install the Prometheus systemd_exporter as a systemd service.
# Usage: sudo ./install-systemd-exporter.sh [version]   (default: 0.6.0)
set -euo pipefail

VERSION="${1:-0.6.0}"
case "$(uname -m)" in
  x86_64)  ARCH=amd64 ;;
  aarch64) ARCH=arm64 ;;
  *) echo "[ERROR] Unsupported architecture: $(uname -m)"; exit 1 ;;
esac

if [[ $EUID -ne 0 ]]; then
  echo "[ERROR] Run as root (sudo)."; exit 1
fi

TARBALL="systemd_exporter-${VERSION}.linux-${ARCH}.tar.gz"
URL="https://github.com/prometheus-community/systemd_exporter/releases/download/v${VERSION}/${TARBALL}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "[INFO] Downloading ${URL}"
curl -fsSL "$URL" -o "$TMP/$TARBALL"
tar -xzf "$TMP/$TARBALL" -C "$TMP"
install -m 0755 "$TMP/systemd_exporter-${VERSION}.linux-${ARCH}/systemd_exporter" /usr/local/bin/systemd_exporter

if ! id systemd_exporter >/dev/null 2>&1; then
  echo "[INFO] Creating system user systemd_exporter"
  useradd --system --no-create-home --shell /usr/sbin/nologin systemd_exporter
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
install -m 0644 "$SCRIPT_DIR/systemd_exporter.service" /etc/systemd/system/systemd_exporter.service

systemctl daemon-reload
systemctl enable --now systemd_exporter

echo "[SUCCESS] systemd_exporter ${VERSION} is running on :9558"
echo "Verify: curl -s localhost:9558/metrics | head"
