# Flashy GRUB Theme

This is the GRUB bootloader theme for Flashy OS with Fallout terminal aesthetic.

## Colors
- **Background**: #001100 (dark green)
- **Foreground/Selected**: #00ff41 (terminal green)
- **Inactive text**: #007722 (dim green)
- **Font**: JetBrains Mono

## Required Images

Create these PNG files with the terminal green color scheme:

### Essential
- `background.png` (1920x1080) - Dark green (#001100) background, optional scanlines or CRT effect
- `border.png` - Menu border with Vault-Tec style edges

### Menu Items
- `select_c.png`, `select_e.png`, `select_w.png` - Selected item backgrounds
- `item_c.png`, `item_e.png`, `item_w.png` - Normal item backgrounds

### Progress Bar
- `progress_bar_c.png`, `progress_bar_e.png`, `progress_bar_w.png` - Progress bar background
- `progress_highlight_c.png`, `progress_highlight_e.png`, `progress_highlight_w.png` - Progress fill

### Scrollbar
- `scrollbar_thumb_c.png`, `scrollbar_thumb_n.png`, `scrollbar_thumb_s.png` - Scrollbar handle
- `scrollbar_frame_c.png`, `scrollbar_frame_n.png`, `scrollbar_frame_s.png` - Scrollbar track

## Installation
Place theme in `/boot/grub/themes/flashy/` and set in `/etc/default/grub`:
```
GRUB_THEME="/boot/grub/themes/flashy/theme.txt"
GRUB_GFXMODE=1920x1080
GRUB_GFXPAYLOAD_LINUX=keep
```

Then run `grub-mkconfig -o /boot/grub/grub.cfg`

## Note
For production, add proper PNG assets. GRUB will use default styling for missing images.
