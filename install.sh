#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
STAGED="$ROOT/stage/opt/libfprint-elan3128"
DEST="/opt/libfprint-elan3128"
DROPIN_DIR="/etc/systemd/system/fprintd.service.d"
DROPIN="$DROPIN_DIR/elan3128.conf"
MODPROBE="/etc/modprobe.d/fingerprint-elan3128.conf"

if [[ ! -f "$STAGED/lib/x86_64-linux-gnu/libfprint-2.so.2.0.0" ]]; then
  "$ROOT/build.sh"
fi

if [[ "$EUID" -ne 0 ]]; then
  exec sudo -- "$0" "$@"
fi

if [[ -e "$DEST" || -e "$DROPIN" || -e "$MODPROBE" ]]; then
  echo "An install target already exists; remove the existing install first." >&2
  exit 1
fi

install -d "$DEST" "$DROPIN_DIR"
cp -a "$STAGED/." "$DEST/"
cat > "$DROPIN" <<'EOF'
[Service]
Environment=LD_LIBRARY_PATH=/opt/libfprint-elan3128/lib/x86_64-linux-gnu
DeviceAllow=/dev/gpiochip0 rw
EOF
cat > "$MODPROBE" <<'EOF'
options spidev bufsiz=32768
EOF
systemctl daemon-reload
echo "Installed to $DEST. Reboot to apply the SPI buffer setting."
echo "No PAM configuration was changed."
