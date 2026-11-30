#!/usr/bin/env bash
# pal-fork one-command rebuild for the office Satellite1 (d0f90c).
#
#   ./scripts/build.sh                compile only
#   ./scripts/build.sh --upload       compile + OTA-flash 10.10.10.136 (needs
#                                     config/secrets.yaml with noise_psk +
#                                     sat1_ota_password; classic OTA port 3232)
#
# Toolchain: ESPHome 2026.10.2 in a local venv (Intel macOS: Python 3.14;
# ESPHome >=2026.11 drops Intel wheels - do not bump the pin casually).
set -euo pipefail
cd "$(dirname "$0")/.."

ESPHOME_VERSION=2026.10.2
VENV="${VENV:-../esphome-venv}"

if [ ! -x "$VENV/bin/esphome" ]; then
  echo "Creating venv at $VENV"
  python3.14 -m venv "$VENV"
  "$VENV/bin/pip" install --upgrade pip
  "$VENV/bin/pip" install "esphome==$ESPHOME_VERSION"
fi

exec "$VENV/bin/esphome" compile config/satellite1.yaml "${@/--upload/}"
