# Flashy OS Easter Eggs

Secret commands and hidden features for Flashy OS!

## The [as] Command

A hidden screensaver command that gives you a relaxing break.

### Quick Install

```bash
cd /home/michael/Flashy/easter-eggs
./install-as-command.sh
```

### What It Does

When you type `[as]` in your terminal:

1. **🔇 Mutes everything** - Pauses all audio (Spotify, YouTube, etc.)
2. **🔊 Sets volume to 25%** - Comfortable listening level
3. **🎵 Plays relaxing audio** - Loops your `as.mp3` file
4. **📺 Shows stream video** - Fullscreen looping video
5. **✨ Restores on exit** - Volume and audio restored when you press ANY key

### Setup

**Required:**
- Video file: `Screencast from 2025-10-09 22-06-53.webm` (already present)

**Optional (for audio):**
- Audio file: `as.mp3` (place in this directory)
- See `AUDIO-SETUP.md` for where to get free relaxing audio

### Usage

```bash
# Just type the command (yes, with the brackets!)
[as]

# Exit anytime
Press ANY key (literally any key on your keyboard!)
```

### Files

- **`simple-video-screensaver.sh`** - Main screensaver script
- **`install-as-command.sh`** - Installer that copies to ~/.local/bin
- **`AUDIO-SETUP.md`** - Guide for finding/adding relaxing audio
- **`as.mp3`** - Your relaxing audio file (not included, see AUDIO-SETUP.md)

## How It Works

The `[as]` command is literally named `[as]` - brackets and all! This is a valid filename in Linux, making it a fun easter egg that looks mysterious.

**Technical details:**
- Uses PulseAudio's `pactl` to manage audio
- Saves current volume before changing it
- Mutes all active sink inputs (playing audio streams)
- Uses cleanup trap to restore everything on exit
- Works with `ffplay` (ffmpeg) or `mpv`

## Uninstall

```bash
rm ~/.local/bin/[as]
```

Then remove the PATH entry from `~/.bashrc` or `~/.zshrc` if desired.

## Customization

### Change Volume Level

Edit `simple-video-screensaver.sh`, find this line:
```bash
pactl set-sink-volume @DEFAULT_SINK@ 25%
```

Change `25%` to your preferred level.

### Change Video

Edit `simple-video-screensaver.sh`, change:
```bash
VIDEO_FILE="/home/michael/Flashy/Screencast from 2025-10-09 22-06-53.webm"
```

### Add Multiple Audio Tracks

Create multiple audio files and modify the script to randomly select one (see AUDIO-SETUP.md for details).

## Distribution

For Flashy OS distribution:
- Package `[as]` command in `/usr/bin/`
- Include default `as.mp3` (Creative Commons licensed)
- Add to welcome screen as easter egg hint
- Flashy mascot can give hints about it

## Ideas for More Easter Eggs

- `[cc]` - Clippy-style random tips
- `[vault]` - Vault-Tec terminal interface
- `[hack]` - Fake Hollywood-style hacking animation
- `[nuke]` - Mini-nuke explosion animation (safe!)
- `[flashy]` - Talk to Flashy mascot

---

**[◉◉] Flashy: "Sometimes you need a break. That's what [as] is for. Enjoy!"**
