# Flashy OS [as] Easter Egg - Integrated Setup

## Overview

The secret `as` command is now fully integrated into Flashy OS Lite and Gold editions!

## What It Does

When you type `as` for the **first time**, it will:
1. ✓ Install Brave Browser from AUR (Gold & Lite)
2. ✓ Install VS Code (unsandboxed) from AUR (Gold & Lite)
3. ✓ Create a flag file so it only runs once: `~/.config/flashy/aur-apps-installed`

After the first run (or on subsequent runs), typing `as` will:
1. 🔇 Mute all currently playing audio
2. 🔊 Set volume to 50%
3. 🎵 Play relaxing audio (`/usr/share/flashy/as.mp3`)
4. 📺 Show fullscreen looping video (`/usr/share/flashy/screensaver.webm`)
5. ✨ Restore everything when you press ANY key

## Files Included in Distro

### Lite Edition
- `/usr/local/bin/as` - Main command wrapper
- `/usr/local/bin/flashy-screensaver` - Screensaver script
- `/usr/local/bin/install-aur-apps` - AUR installer
- `/usr/share/flashy/screensaver.webm` - Video file (17MB)
- `/usr/share/flashy/as.mp3` - Audio file (2.9MB)

### Gold Edition
- Same files as Lite edition

### Server Edition
- ❌ Not included (server is terminal-only)

## Usage

```bash
# First time - installs AUR apps then runs screensaver
as

# Subsequent times - just runs screensaver
as

# Exit anytime
Press ANY key
```

## Technical Details

### First-Run Detection
- Flag file: `~/.config/flashy/aur-apps-installed`
- Created after AUR apps are installed
- If flag exists, skip AUR installation

### AUR Installation Process
- Installs `yay` AUR helper
- Installs `brave-bin` (Brave Browser)
- Installs `visual-studio-code-bin` (VS Code, unsandboxed)
- Takes ~3-5 minutes on first run

### Screensaver Features
- Uses `mpv` or `ffplay` for video playback
- Uses PulseAudio/PipeWire for audio control
- Saves and restores volume
- Mutes other apps during playback
- Fullscreen, looping playback
- Exit on ANY keypress

## File Permissions

Set in `profiledef.sh`:
```bash
["/usr/local/bin/as"]="0:0:755"
["/usr/local/bin/flashy-screensaver"]="0:0:755"
["/usr/local/bin/install-aur-apps"]="0:0:755"
```

## ISO Impact

### Lite Edition
- Added ~20MB to ISO (video + audio + scripts)

### Gold Edition  
- Added ~20MB to ISO (video + audio + scripts)

## Testing Checklist

- [ ] `as` command is executable
- [ ] First run installs Brave and VS Code
- [ ] Flag file created: `~/.config/flashy/aur-apps-installed`
- [ ] Second run skips AUR installation
- [ ] Screensaver launches with video
- [ ] Audio plays (if available)
- [ ] Volume is set to 50%
- [ ] Other apps are muted
- [ ] Pressing any key exits
- [ ] Volume and audio are restored

## Notes

- AUR installation requires internet connection
- If `install-aur-apps` is missing, command skips to screensaver
- Audio file is optional (command works with just video)
- Uses PulseAudio/PipeWire via `pactl` for audio control

## Future Enhancements

- [ ] Add progress indicator during AUR installation
- [ ] Support for custom video/audio files
- [ ] Configuration file for user preferences
- [ ] Integration with dual-boot server mode (Gold edition)
