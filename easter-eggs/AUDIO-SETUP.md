# [as] Command Audio Setup

The `[as]` command plays relaxing audio alongside the stream video.

## Audio File Location

Place your relaxing audio file here:
```
/home/michael/Flashy/easter-eggs/as.mp3
```

## What Happens When You Run [as]

1. **Mutes all currently playing audio** (Spotify, YouTube, etc.)
2. **Sets system volume to 25%** (comfortable listening level)
3. **Plays your `as.mp3` file** on loop
4. **Displays the stream video** fullscreen on loop
5. **Restores everything when you exit** (press `q` or `Esc`)

## Finding Relaxing Audio

### Recommended Sources (Free & Legal)

**YouTube Audio Library:**
- https://studio.youtube.com/channel/UC.../music
- Free, no attribution required
- Search for "ambient", "meditation", "lo-fi"

**Free Music Archive:**
- https://freemusicarchive.org/
- Search: "ambient", "drone", "chillout"
- Filter by CC0 license

**ccMixter:**
- http://ccmixter.org/
- Creative Commons licensed
- Good ambient/electronic selection

**Incompetech:**
- https://incompetech.com/music/
- Royalty-free, attribution required
- Search "ambient" or "peaceful"

### Download Example

Using `youtube-dl` or `yt-dlp`:
```bash
# Install yt-dlp
sudo pacman -S yt-dlp

# Download audio from YouTube video
yt-dlp -x --audio-format mp3 -o "as.mp3" "https://youtube.com/watch?v=..."

# Move to easter-eggs directory
mv as.mp3 /home/michael/Flashy/easter-eggs/
```

### Suggested Searches

- "[adult swim] bumps music"
- "lofi hip hop study music"
- "ambient space music"
- "chillwave mix"
- "vaporwave aesthetic"
- "jazz cafe ambience"

## Creating Your Own Loop

If you have an audio file that's too short:

```bash
# Loop audio 10 times to make it longer
ffmpeg -stream_loop 10 -i short.mp3 -c copy as.mp3
```

## Testing

Test the audio separately:
```bash
mpv /home/michael/Flashy/easter-eggs/as.mp3
```

## Volume Control

The script automatically:
- Saves your current volume
- Sets to 25% during playback
- Restores original volume when you exit

You can change the volume in the script by editing this line:
```bash
pactl set-sink-volume @DEFAULT_SINK@ 25%
```

Change `25%` to whatever you prefer (e.g., `15%`, `30%`).

## Troubleshooting

**"Audio file not found"**
- Make sure `as.mp3` exists in `/home/michael/Flashy/easter-eggs/`
- Script will continue with video only if audio is missing

**Audio doesn't play**
- Install PulseAudio tools: `sudo pacman -S pulseaudio pulseaudio-alsa`
- Check audio file: `file as.mp3`
- Try a different format (the script uses mp3)

**Other audio doesn't mute**
- Script uses PulseAudio's `pactl`
- If using ALSA only, you may need to manually pause other apps

**Volume not restored**
- Script uses a cleanup trap that runs on exit
- Should work even if you force quit (Ctrl+C)

## Advanced: Multiple Audio Tracks

Want different audio for different moods? Create variants:

```bash
# Create different audio files
/home/michael/Flashy/easter-eggs/as-chill.mp3
/home/michael/Flashy/easter-eggs/as-jazz.mp3
/home/michael/Flashy/easter-eggs/as-ambient.mp3

# Modify the script to randomly select one:
AUDIO_FILES=(
    "/home/michael/Flashy/easter-eggs/as-chill.mp3"
    "/home/michael/Flashy/easter-eggs/as-jazz.mp3"
    "/home/michael/Flashy/easter-eggs/as-ambient.mp3"
)
AUDIO_FILE="${AUDIO_FILES[$RANDOM % ${#AUDIO_FILES[@]}]}"
```

---

**[◉◉] Flashy: "Find some chill vibes for your break time. You've earned it!"**
