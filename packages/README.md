# packages/

This directory contains Flashy-specific packaging for components that implement the Zorin-like UX: appearance/layouts, welcome/first-run, software center wrappers, and other small utilities.

Conventions
- Each package lives in `packages/<pkgname>/PKGBUILD` (Arch PKGBUILD template for this repo).
- Keep POC packages minimal and create runtime assets in `pkgdir` via the `package()` function so CI can build without external sources.
- Use `scripts/build-packages.sh` to build all packages and produce a local repository under `out/repo`.

Packages in this POC
- `flashy-appearance` — layout presets and theme application (POC)
- `flashy-welcome` — first-run wizard (POC)
- `flashy-software` — wrapper for app-store / Flatpak integration (POC)
 - `flashy-theme` — GTK theme assets (POC)
 - `flashy-icons` — Icon theme assets (POC)
 - `flashy-mascot` — mascot and wallpaper assets (POC)

Additional packages:
- `flashy-terminal` — terminal configuration (Alacritty) (POC)

Add new packages by creating a folder with a `PKGBUILD` following the same minimal pattern used by the examples.
