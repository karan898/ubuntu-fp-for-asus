#!/usr/bin/env bash
set -euo pipefail

DEST="/opt/libfprint-elan3128"
DROPIN="/etc/systemd/system/fprintd.service.d/elan3128.conf"
MODPROBE="/etc/modprobe.d/fingerprint-elan3128.conf"

if [[ "$EUID" -ne 0 ]]; then
  exec sudo -- "$0" "$@"
fi

if [[ -e "$DROPIN" ]]; then
  rm -- "$DROPIN"
fi
if [[ -e "$MODPROBE" ]]; then
  rm -- "$MODPROBE"
fi
if [[ -d "$DEST" ]]; then
  rm -r -- "$DEST"
fi
systemctl daemon-reload
systemctl restart fprintd.service || true
echo "Removed the experimental library and its system configuration."
echo "Enrolled fingerprints were not deleted. Reboot to reset the SPI buffer setting."
