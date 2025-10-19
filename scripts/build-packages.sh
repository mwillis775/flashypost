#!/usr/bin/env bash
set -euo pipefail

# Build all packages under packages/ and assemble a local pacman repo in out/repo
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PKG_DIR="$ROOT_DIR/packages"
# Default output dir for packages (can be overridden by PKGDEST env)
OUT_DIR="$ROOT_DIR/out/repo"
PKGDEST="${PKGDEST:-$OUT_DIR}"
SRCDEST="${SRCDEST:-$ROOT_DIR/.cache/src}"
mkdir -p "$OUT_DIR"
mkdir -p "$(dirname "$PKGDEST")" || true
mkdir -p "$PKGDEST" || true
mkdir -p "$SRCDEST" || true

if ! command -v makepkg >/dev/null 2>&1; then
  if command -v docker >/dev/null 2>&1; then
    echo "makepkg not found locally but Docker is available — launching containerized build helper..."
    exec "$ROOT_DIR/scripts/build-packages-docker.sh"
  elif command -v podman >/dev/null 2>&1; then
    echo "makepkg not found locally but Podman is available — launching containerized build helper (podman)..."
    exec "$ROOT_DIR/scripts/build-packages-podman.sh"
  fi
  echo "makepkg not found. Install 'base-devel' on an Arch environment or run this script inside an Arch container."
  exit 1
fi

# Run manifest verification before building
if [ -x "$ROOT_DIR/scripts/verify-manifest.sh" ] || [ -f "$ROOT_DIR/scripts/verify-manifest.sh" ]; then
  echo "Running manifest verification"
  bash "$ROOT_DIR/scripts/verify-manifest.sh"
fi

# Force XZ packages for predictable extraction in CI
export PKGEXT='.pkg.tar.xz'

for pkg in "$PKG_DIR"/*; do
  if [ -f "$pkg/PKGBUILD" ]; then
    echo "Building package: $(basename "$pkg")"
    # Pre-stage nested local sources into the global SRCDEST directory while
    # preserving their relative paths. This allows makepkg to assemble the
    # expected $srcdir/<path> layout so package() can reference files like
    # "$srcdir/layouts/flashy.dconf" correctly.
    STAGED_SOURCES=()
    SRCDEST_ROOT="${SRCDEST:-$ROOT/.cache/src}"
    mkdir -p "$SRCDEST_ROOT"
    while IFS= read -r f; do
      [ -f "$f" ] || continue
      relpath=${f#"$pkg/"}
      dest="$SRCDEST_ROOT/$relpath"
      if [ ! -e "$dest" ]; then
        mkdir -p "$(dirname "$dest")"
        cp -a "$f" "$dest"
        STAGED_SOURCES+=("$dest")
      fi
    done < <(find "$pkg" -type f -mindepth 2 -maxdepth 10 -print)

    # Use explicit destinations so makepkg writes to the cached pkg/src dirs
    (cd "$pkg" && \
      PKGDEST="$PKGDEST" SRCDEST="$SRCDEST" makepkg --noconfirm --clean --skippgpcheck --nodeps)

    # (Optional) cleanup of staged sources is intentionally omitted so the
    # SRCDEST cache can be re-used across builds. If desired, add cleanup
    # here to remove entries in STAGED_SOURCES after building.
    # Copy produced packages from PKGDEST into the local repo output dir
    for file in "$PKGDEST"/*.pkg.*; do
      [ -e "$file" ] || continue
      if [ "${PKGDEST%/}" != "${OUT_DIR%/}" ]; then
        cp -v "$file" "$OUT_DIR/"
      else
        echo "PKGDEST and OUT_DIR are the same; skipping copy for $file"
      fi
    done
  fi
done

if [ "$(ls -A "$OUT_DIR" 2>/dev/null || true)" ]; then
  if command -v repo-add >/dev/null 2>&1; then
    repo-add "$OUT_DIR/flashy-local.db.tar.gz" "$OUT_DIR"/*.pkg.* || true
    echo "Created local repo at: $OUT_DIR"
  else
    echo "Built packages are in $OUT_DIR. Install 'pacman-contrib' (repo-add) to create a repo DB." 
  fi
  # Run package tests
  if [ -x "$ROOT_DIR/scripts/run-package-tests.sh" ] || [ -f "$ROOT_DIR/scripts/run-package-tests.sh" ]; then
    bash "$ROOT_DIR/scripts/run-package-tests.sh"
  fi
else
  echo "No packages were produced. Check PKGBUILDs in $PKG_DIR"
fi
