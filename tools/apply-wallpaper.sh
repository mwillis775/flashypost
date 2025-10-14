#!/usr/bin/env bash
# apply-wallpaper.sh
# Usage: ./apply-wallpaper.sh /path/to/new-wallpaper.png

set -euo pipefail

SRC_IMAGE="$1"

if [[ ! -f "$SRC_IMAGE" ]]; then
  echo "Source image not found: $SRC_IMAGE"
  exit 2
fi

# Check for ImageMagick
if ! command -v convert >/dev/null 2>&1; then
  echo "ImageMagick 'convert' not found. Install it and re-run (apt: imagemagick, pacman: imagemagick)."
  exit 3
fi

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

declare -a EDITIONS=(
  "build/archiso-configs/flashy-lite/airootfs/usr/share/backgrounds/flashy"
  "build/archiso-configs/flashy-gold/airootfs/usr/share/backgrounds/flashy"
  "build/archiso-configs/flashy-server/airootfs/usr/share/backgrounds/flashy"
)

echo "Creating resized wallpapers from: $SRC_IMAGE"

# Sizes to generate: desktop 1920x1080, 4k, 1366x768, small icon, grub splash 1280x720, plymouth background 1920x1080
declare -A SIZES=(
  [wallpaper-1920x1080]=1920x1080
  [wallpaper-3840x2160]=3840x2160
  [wallpaper-1366x768]=1366x768
  [splash-1280x720]=1280x720
  [plymouth-1920x1080]=1920x1080
  [icon-512x512]=512x512
)

TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

for name in "${!SIZES[@]}"; do
  size=${SIZES[$name]}
  out="$TMPDIR/${name}.png"
  echo "  - Generating $name -> $size"
  convert "$SRC_IMAGE" -strip -resize "$size^" -gravity center -extent "$size" -quality 90 "$out"
done

echo "Copying generated wallpapers to edition directories..."
for edition in "${EDITIONS[@]}"; do
  dest="$ROOT_DIR/$edition"
  mkdir -p "$dest"
  echo "  -> $dest"
  # Primary wallpaper
  cp "$TMPDIR/wallpaper-1920x1080.png" "$dest/flashy-terminal.png"
  # Grub/syslinux splash
  cp "$TMPDIR/splash-1280x720.png" "$dest/splash.png"
  # Plymouth background
  ply_dest="$ROOT_DIR/$(dirname "$edition")/airootfs/usr/share/plymouth/themes/flashy"
  if [[ -d "$ply_dest" ]]; then
    cp "$TMPDIR/plymouth-1920x1080.png" "$ply_dest/background.png"
  fi
done

# Also place icon in usr/share/flashy if exists
SHARE_DIRS=(
  "$ROOT_DIR/build/archiso-configs/flashy-lite/airootfs/usr/share/flashy"
  "$ROOT_DIR/build/archiso-configs/flashy-gold/airootfs/usr/share/flashy"
  "$ROOT_DIR/build/archiso-configs/flashy-server/airootfs/usr/share/flashy"
)
for share in "${SHARE_DIRS[@]}"; do
  if [[ -d "$share" ]]; then
    cp "$TMPDIR/icon-512x512.png" "$share/icon.png"
  fi
done

echo "Done. Wallpapers and splashes updated."
