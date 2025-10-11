# Fallout Terminal Theme

## Visual Design Specifications

### Color Palette
```css
/* Primary Colors */
--terminal-green: #00ff41        /* Bright matrix green */
--terminal-amber: #ffb000        /* Amber warnings */
--terminal-background: #000000   /* OLED black (true black) */
--terminal-text: #00cc33         /* Standard text green */
--terminal-dim: #008822          /* Dimmed text */
--terminal-cursor: #00ff41       /* Blinking cursor */

/* Status Colors */
--error-red: #ff0000            /* Critical errors */
--warning-yellow: #ffff00       /* Warnings */
--success-green: #00ff00        /* Success messages */
--info-cyan: #00ffff            /* Information */
```

### Typography
- **Primary Font**: "Courier New" or "Monaco" (monospace)
- **Fallback**: "Consolas", "Liberation Mono", monospace
- **Font Size**: 14px default, scalable
- **Character Spacing**: 1.2em line height for readability
- **Font Weight**: Normal (retro terminals weren't bold)

### Visual Effects
- **Scanlines**: Subtle horizontal lines across the screen
- **CRT Curvature**: Optional slight screen curve effect
- **Glow Effect**: Soft green glow around text
- **Flicker**: Very subtle screen flicker (can be disabled)
- **Boot Sequence**: Animated boot-up with BIOS-style text

### Terminal Features
- **Prompt Style**: `[flashy@wasteland ~]$` format
- **Progress Bars**: ASCII art with Pip-Boy style
- **Notifications**: Pop-up windows with retro styling
- **Window Decorations**: Minimalist with green accent borders

### Sound Effects (Optional)
- **Keystroke**: Mechanical keyboard click
- **Error**: Warning beep
- **Success**: Confirmation chime
- **Boot**: Computer startup sound

### Implementation Files
- `terminal.css` - Main stylesheet
- `sounds/` - Audio files for terminal sounds
- `fonts/` - Custom bitmap fonts
- `scripts/` - JavaScript for effects

### Compatibility
- **Terminal Emulators**: Works with gnome-terminal, konsole, alacritty
- **Shell Integration**: Bash, Zsh, Fish compatible
- **System Integration**: Systemd boot splash, Plymouth theme

---

*"The interface that survived the great war."*