# Flashy Terminal XFWM4 Theme

This is a custom window decoration theme for XFCE's window manager (xfwm4) with a Fallout terminal aesthetic.

## Colors
- **Active window text**: #00ff41 (terminal green)
- **Inactive window text**: #007722 (dim green)
- **Background**: #001100 (dark green)

## Button Images
The theme requires button PNG files for:
- close-active.png, close-inactive.png
- hide-active.png, hide-inactive.png
- maximize-active.png, maximize-inactive.png
- menu-active.png, menu-inactive.png
- shade-active.png, shade-inactive.png
- stick-active.png, stick-inactive.png

## Creating Button Images
You can create simple terminal-style button images using GIMP or any image editor:
1. Size: 22x22px
2. Active: Dark green (#001100) background, bright green (#00ff41) shapes
3. Inactive: Darker green (#000800) background, dim green (#007722) shapes

For a simple look, use squares/rectangles with green borders matching the terminal aesthetic.

## Installation
The theme is automatically installed to `/usr/share/themes/Flashy-Terminal/` and set in the XFCE configuration.

## Note
For production, add proper button PNG files. For now, XFWM4 will fallback to default buttons with custom colors from themerc.
