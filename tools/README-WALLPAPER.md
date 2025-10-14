apply-wallpaper.sh
===================

This small helper script resizes a source image into multiple resolutions and copies them to the live image and Plymouth theme directories used by the build system.

Requirements
------------
- ImageMagick (convert)

Usage
-----
From the repository root:

```bash
./tools/apply-wallpaper.sh /path/to/new-wallpaper.png
```

Files updated
-------------
- `build/archiso-configs/*/airootfs/usr/share/backgrounds/flashy/flashy-terminal.png`
- `build/archiso-configs/*/airootfs/usr/share/backgrounds/flashy/splash.png`
- `build/archiso-configs/*/airootfs/usr/share/plymouth/themes/flashy/background.png`
- `build/archiso-configs/*/airootfs/usr/share/flashy/icon.png` (if directory exists)

Notes
-----
- The script preserves aspect ratio and crops to the target size, centered.
- It does not alter git history — generated files will be untracked until you add/commit them.
