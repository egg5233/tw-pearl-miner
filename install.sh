#!/usr/bin/env bash
# tw-pearl-miner Linux installer — downloads, checks and extracts the latest release.
#   curl -fsSL https://github.com/egg5233/tw-pearl-miner/raw/main/install.sh | bash
# or: ./install.sh [install-dir]   (default: ~/tw-pearl-miner)
#
# The package is chosen by the NVIDIA driver on this machine:
#   driver 580 or newer -> tw-pearl-miner-<version>.tar.gz
#   driver below 580    -> tw-pearl-miner-<version>.c12.tar.gz
# Optional: TWPM_VERSION=3.6.0 pins a version; TWPM_PACKAGE=default|c12 picks the package yourself.
set -euo pipefail

REPO="https://github.com/egg5233/tw-pearl-miner"
DEST="${1:-$HOME/tw-pearl-miner}"

for tool in curl tar sha256sum awk; do
  command -v "$tool" >/dev/null || { echo "need '$tool'"; exit 1; }
done

# Version: the latest release (its tag is vX.Y.Z), unless TWPM_VERSION is set.
VER="${TWPM_VERSION:-}"
if [ -z "$VER" ]; then
  TAG_URL="$(curl -fsSLI -o /dev/null -w '%{url_effective}' "$REPO/releases/latest")"
  VER="${TAG_URL##*/v}"
fi
case "$VER" in
  ''|*[!0-9.]*) echo "could not read the latest version (got '$VER'); set TWPM_VERSION=X.Y.Z and run again"; exit 1 ;;
esac

# Package: by driver version, unless TWPM_PACKAGE is set.
PKG="${TWPM_PACKAGE:-}"
if [ -z "$PKG" ]; then
  PKG=default
  if command -v nvidia-smi >/dev/null 2>&1; then
    DRV="$(nvidia-smi --query-gpu=driver_version --format=csv,noheader 2>/dev/null | head -n 1 | cut -d. -f1 || true)"
    case "$DRV" in
      ''|*[!0-9]*) ;;
      *) if [ "$DRV" -lt 580 ]; then PKG=c12; fi ;;
    esac
  fi
fi
case "$PKG" in
  default) FILE="tw-pearl-miner-$VER.tar.gz" ;;
  c12)     FILE="tw-pearl-miner-$VER.c12.tar.gz" ;;
  *) echo "TWPM_PACKAGE must be 'default' or 'c12'"; exit 1 ;;
esac

BASE="$REPO/releases/download/v$VER"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Installing tw-pearl-miner $VER ($FILE) -> $DEST"
curl -fsSL -o "$TMP/SHA256SUMS" "$BASE/SHA256SUMS"
curl -fsSL -o "$TMP/$FILE" "$BASE/$FILE"

# The download must match the release's SHA256SUMS before anything is extracted.
if ! ( cd "$TMP" && awk -v f="$FILE" '$2 == f' SHA256SUMS | sha256sum -c - >/dev/null 2>&1 ); then
  echo "checksum mismatch for $FILE: nothing was installed. Try again, or download it by hand from $REPO/releases"
  exit 1
fi

mkdir -p "$DEST"
tar xzf "$TMP/$FILE" -C "$DEST" --strip-components=1
chmod +x "$DEST/pearl-gpu-miner" "$DEST/start.sh"

# The miner checks its own release signature (no GPU or network needed).
if ! "$DEST/pearl-gpu-miner" --verify; then
  echo "the installed miner did not pass its own release check: do not run it; download again from $REPO/releases"
  exit 1
fi

echo
echo "Installed. Next:"
echo "  1) edit $DEST/start.sh and set WALLET (your prl1... address) and POOL (your mining pool)"
echo "  2) cd $DEST && ./start.sh"
echo
echo "If an older miner is still running on these GPUs, stop it first: one miner per GPU."
if [ "$PKG" = c12 ]; then
  echo "This is the package for NVIDIA drivers below 580. With driver 580 or newer, run the installer again to get the default package."
else
  echo "Requires an NVIDIA driver 580 or newer. On an older driver, run the installer with TWPM_PACKAGE=c12."
fi
